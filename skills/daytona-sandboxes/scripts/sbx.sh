#!/usr/bin/env bash
# Drive Daytona v2 sandboxes from a local agent. Needs: daytona CLI 2.x, DAYTONA_API_KEY, git, tar, jq.
set -euo pipefail

usage() {
  cat <<'U'
sbx.sh up    [--image I] [--timeout DUR] [--cpu N] [--memory MIB] [--user U] [--empty]   create a sandbox, upload the git repo in $PWD, print its ID
sbx.sh run   [--image I] [--timeout DUR] [--cpu N] [--memory MIB] [--user U] [--empty] -- 'CMD'
                                                         one-shot: up, run CMD, stream output, delete, return CMD's exit code
sbx.sh files                                             list what up and run would upload
sbx.sh env   ID VAR...                                   copy local environment variables into the sandbox for later jobs
sbx.sh start ID 'CMD' [FILE]                             run CMD in the background; FILE (or - for stdin) becomes its stdin
sbx.sh status ID                                         running | exit code of the last job, plus the log tail
sbx.sh wait  ID [SEC]                                    block until the job ends and return its exit code (default 540 s;
                                                         124: still running, 125: sandbox unreachable)
sbx.sh logs  ID [out|err]                                full output of the last job
sbx.sh exec  ID 'CMD'                                    run CMD in the foreground in the work directory
sbx.sh diff  ID                                          binary-safe patch of everything changed since upload
sbx.sh get   ID REMOTE LOCAL                             download one file (REMOTE is relative to the home directory)
sbx.sh down  ID...                                       delete sandboxes
U
}

die() { echo "sbx: $*" >&2; exit 2; }
WORK=work   # relative to the sandbox user's home

rxi() { daytona sandbox exec "$1" --timeout 24h --shell -- "$2"; }
rx()  { rxi "$@" </dev/null; }

# Tracked and unignored files of the whole repository, NUL-separated. Submodules and nested repositories are skipped.
files() {
  git ls-files -coz --exclude-standard | while IFS= read -r -d '' f; do
    if [ -L "$f" ] || [ -f "$f" ]; then printf '%s\0' "$f"
    elif [ -d "$f" ]; then echo "sbx: skipped nested repository $f" >&2; fi
  done
}
root() { cd "$(git rev-parse --show-toplevel)"; }
pack() { (root; files | COPYFILE_DISABLE=1 tar --no-xattrs --null -czf - -T -); }

remove() { daytona sandbox delete "$1" -y </dev/null; }

# Until ID is handed to the caller, any failure or Ctrl-C deletes the sandbox.
ID='' CREATING=''
cleanup() {
  local rc=$?; trap - EXIT
  if [ -n "$ID" ]; then
    remove "$ID" >/dev/null || echo "sbx: could not delete sandbox $ID, delete it manually" >&2
  elif [ -n "$CREATING" ]; then
    echo "sbx: creation was interrupted, check the sandbox list for a leftover" >&2
  fi
  exit "$rc"
}
guard() { trap cleanup EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; }

up() { # sets ID; $1 = task | agent
  local mode=$1 image="" timeout=2h cpu="" memory="" user="" empty="" args; shift
  while [ $# -gt 0 ]; do
    case $1 in
      --image) image=$2; shift 2 ;;
      --timeout) timeout=$2; shift 2 ;;
      --cpu) cpu=$2; shift 2 ;;
      --memory) memory=$2; shift 2 ;;
      --user) user=$2; shift 2 ;;
      --empty) empty=1; shift ;;
      *) die "unknown option $1" ;;
    esac
  done
  [ -n "$empty" ] || git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not a git repository (use --empty)"
  # Wall-clock deadline instead of an idle timeout: a background job does not count as activity.
  args=(--lifecycle-timeout "$timeout")
  if [ "$mode" = agent ]; then args+=(--persistent --on-lifecycle-timeout pause); else args+=(--on-lifecycle-timeout delete); fi
  [ -z "$image" ]  || args+=(--image "$image")
  [ -z "$cpu" ]    || args+=(--cpu "$cpu" --cpu-max "$cpu")
  [ -z "$memory" ] || args+=(--memory "$memory" --memory-max "$memory")
  [ -z "$user" ]   || args+=(--user "$user")
  CREATING=1
  ID=$(daytona sandbox create "${args[@]}" -o json </dev/null | jq -r '.id // empty')
  [ -n "$ID" ] || die "sandbox was not created"
  rx "$ID" "mkdir -p ~/$WORK ~/.sbx && touch ~/.sbx/env && chmod 600 ~/.sbx/env"
  if [ -z "$empty" ]; then
    pack | rxi "$ID" "tar -xzf - -C ~/$WORK"
    rx "$ID" "cd ~/$WORK && git init -q && git add -A -f && git -c user.name=sbx -c user.email=sbx@localhost commit -q --allow-empty -m base && git tag sbx-base"
  fi
}

cmd=${1:-}; [ $# -gt 0 ] && shift
case $cmd in
  up) guard; up agent "$@"; echo "$ID"; ID='' CREATING='' ;;
  files) root; files | tr '\0' '\n' ;;
  run)
    opts=(); while [ $# -gt 0 ] && [ "$1" != -- ]; do opts+=("$1"); shift; done
    [ $# -ge 2 ] || die "usage: run [options] -- 'CMD'"; shift
    guard
    up task ${opts[@]+"${opts[@]}"}
    rx "$ID" "cd ~/$WORK && $*" ;;
  env)
    ID=$1; shift
    for v in "$@"; do [ -n "${!v:-}" ] || die "$v is not set locally"; printf 'export %s=%q\n' "$v" "${!v}"; done \
      | rxi "$ID" 'cat >> ~/.sbx/env' ;;
  start)
    ID=$1
    case ${3:-} in
      '') rx "$ID" ': > ~/.sbx/in' ;;
      -)  rxi "$ID" 'cat > ~/.sbx/in' ;;
      *)  rxi "$ID" 'cat > ~/.sbx/in' < "$3" ;;
    esac
    printf '%s\n' "$2" | rxi "$ID" 'cat > ~/.sbx/job.sh; rm -f ~/.sbx/exit'
    rx "$ID" "nohup bash -c 'cd ~/$WORK && . ~/.sbx/env && bash ~/.sbx/job.sh < ~/.sbx/in > ~/.sbx/out 2> ~/.sbx/err; echo \$? > ~/.sbx/exit' >/dev/null 2>&1 &"
    echo started ;;
  status) rx "$1" 'if [ -f ~/.sbx/exit ]; then echo "exit $(cat ~/.sbx/exit)"; else echo running; fi; tail -c 2000 ~/.sbx/out; tail -c 1000 ~/.sbx/err >&2' ;;
  wait)
    end=$(( $(date +%s) + ${2:-540} )) fails=0
    while :; do
      if r=$(rx "$1" 'if [ -f ~/.sbx/exit ]; then cat ~/.sbx/exit; else echo running; fi'); then
        fails=0
        case $r in ''|running) ;; *) echo "exit $r"; exit "$r" ;; esac
      else
        fails=$((fails + 1)); [ "$fails" -lt 3 ] || { echo "sbx: cannot reach sandbox $1" >&2; exit 125; }
      fi
      [ "$(date +%s)" -lt "$end" ] || { echo "still running" >&2; exit 124; }
      sleep 5
    done ;;
  logs) rx "$1" "cat ~/.sbx/${2:-out}" ;;
  exec) rx "$1" "cd ~/$WORK && . ~/.sbx/env && $2" ;;
  diff) # base64: exec output is decoded as text, which would damage non-UTF-8 files
    rx "$1" "cd ~/$WORK && git add -A && git diff --cached --binary sbx-base > ~/.sbx/patch && base64 < ~/.sbx/patch" | base64 -d ;;
  get)
    case $2 in /*) src=$2 ;; *) src=$(rx "$1" 'printf %s "$HOME"')/$2 ;; esac   # cp accepts absolute paths only
    daytona sandbox cp "$1:$src" "$3.part" </dev/null >/dev/null && mv "$3.part" "$3" ;;
  down)
    rc=0; for i in "$@"; do if remove "$i" >/dev/null; then echo "deleted $i"; else echo "sbx: could not delete $i" >&2; rc=1; fi; done
    exit "$rc" ;;
  *) usage; [ "$cmd" = help ] || [ "$cmd" = --help ] || exit 2 ;;
esac
