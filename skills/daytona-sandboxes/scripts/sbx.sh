#!/usr/bin/env bash
# Drive Daytona v2 sandboxes from a local agent. Needs: daytona CLI 2.x, DAYTONA_API_KEY, git, tar, perl, jq.
set -euo pipefail

usage() {
  cat <<'U'
sbx.sh up  [OPTIONS]                                     create a sandbox, upload the git repo in $PWD, print its ID
           --image I  --timeout DUR  --cpu CORES  --memory MIB  --user U  --name N
           --label K=V  --volume VOL:/PATH[:ro]  (both repeatable)  --empty (no upload)
sbx.sh run [OPTIONS] -- 'CMD'                            one-shot: up, run CMD, stream output, delete, return CMD's exit code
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
sbx.sh collect ID DIR [SEC]                              wait, save out, err, exit and patch to DIR, then stop paying:
                                                         exit 0 deletes the sandbox, otherwise it is paused (stopped with a volume);
                                                         returns the job's exit code, or 123 if the sandbox could not be shut down
sbx.sh ls [K=V]                                          all sandboxes with the state of their last job
sbx.sh down  ID...                                       delete sandboxes

Calls that hang are stopped after SBX_CALL_TIMEOUT seconds (default 120); transfers after
SBX_TRANSFER_TIMEOUT (1800); foreground commands after SBX_EXEC_TIMEOUT (86400).
U
}

die() { echo "sbx: $*" >&2; exit 2; }
WORK=work   # relative to the sandbox user's home

# limit SEC CMD...: exit 124 if CMD hangs. macOS has no timeout(1). CMD gets its own process group,
# so nothing it started outlives it; Ctrl-C is passed on.
limit() {
  perl -e 'my $t = shift; my $p = fork; if (!$p) { setpgrp(0, 0); exec @ARGV or exit 127 }
    setpgrp($p, $p);
    sub stop { my $c = shift; $SIG{$_} = "IGNORE" for qw(ALRM INT TERM); kill "TERM", -$p;
      for (1 .. 20) { last if waitpid($p, 1) == $p; select undef, undef, undef, 0.1 }
      kill "KILL", -$p; waitpid $p, 0; exit $c }
    $SIG{ALRM} = sub { print STDERR "sbx: no answer after $t s\n"; stop(124) };
    $SIG{INT} = sub { stop(130) }; $SIG{TERM} = sub { stop(143) };
    alarm $t; 1 until waitpid($p, 0) == $p; exit($? & 127 ? 128 + ($? & 127) : $? >> 8)' "$@"
}
LIMIT=${SBX_CALL_TIMEOUT:-120} TRANSFER=${SBX_TRANSFER_TIMEOUT:-1800} LONG=${SBX_EXEC_TIMEOUT:-86400}
rxi() { limit "$LIMIT" daytona sandbox exec "$1" --timeout 24h --shell -- "$2"; }
rx()  { rxi "$@" </dev/null; }

# Tracked and unignored files of the whole repository, NUL-separated. Submodules and nested repositories are skipped.
files() {
  git ls-files -coz --exclude-standard | while IFS= read -r -d '' f; do
    if [ -L "$f" ] || [ -f "$f" ]; then printf '%s\0' "$f"
    elif [ -d "$f" ]; then echo "sbx: skipped nested repository $f" >&2; fi
  done
}
root() { cd "$(git rev-parse --show-toplevel)"; }

remove() { limit "$LIMIT" daytona sandbox delete "$1" -y </dev/null; }
# A sandbox with a volume cannot pause; stop keeps its disk but ends its processes.
halt() { # prints what was done
  if rx "$1" '[ -f ~/.sbx/volume ]'; then limit "$LIMIT" daytona sandbox stop "$1" </dev/null >/dev/null && echo stopped
  else limit "$LIMIT" daytona sandbox pause "$1" </dev/null >/dev/null && echo paused; fi
}

# Until ID is handed to the caller, any failure or Ctrl-C deletes the sandbox.
ID='' CREATING=''
cleanup() {
  local rc=$?; trap - EXIT
  if [ -n "$ID" ]; then
    remove "$ID" >/dev/null || echo "sbx: could not delete sandbox $ID, delete it manually" >&2
  elif [ -n "$CREATING" ]; then
    remove "$CREATING" >/dev/null 2>&1 || echo "sbx: creation failed or was interrupted, check the sandbox list for $CREATING" >&2
  fi
  exit "$rc"
}
guard() { trap cleanup EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; }

# MANIFEST: NUL-separated paths in, "type hash TAB path NUL" out, from raw bytes; missing files are left out.
# Runs on both sides, so it must not contain single quotes and uses no modules: small images lack them.
MANIFEST='undef $/; my (@b, %t);
  sub flush { return unless @b; open my $g, "-|", "git", "hash-object", "--no-filters", "--", @b or die $!;
    my @h = split /\n/, <$g>; close $g or die "git hash-object failed"; @h == @b or die "hash count";
    print "$t{$b[$_]} $h[$_]\t$b[$_]\0" for 0 .. $#b; @b = () }
  for my $f (split /\0/, <STDIN>) { my @s = lstat $f or next;
    if (-l _) { print "l ", unpack("H*", readlink $f), "\t$f\0" }
    elsif (-f _) { $t{$f} = $s[2] & 0100 ? "x" : "f"; push @b, $f; flush() if @b == 500 } }
  flush()'

# Upload what differs from the sandbox: everything the first time, only changes when it started from
# an image with an earlier upload. The tag sbx-base marks the result; diff starts there.
upload() { # runs in a subshell
  TMP=$(mktemp -d); trap 'rm -r "$TMP"' EXIT; root; LIMIT=$TRANSFER
  files > "$TMP/paths"
  perl -e "$MANIFEST" < "$TMP/paths" > "$TMP/local"
  # base64: exec output is decoded as text
  rx "$ID" "cd ~/$WORK && if [ -f .git/sbx-paths ]; then perl -e '$MANIFEST' < .git/sbx-paths > ~/.sbx/remote && base64 < ~/.sbx/remote; fi" | base64 -d > "$TMP/remote"
  perl -e 'my ($d) = @ARGV; $/ = "\0"; my (%l, %r);
    for (["local", \%l], ["remote", \%r]) { my ($n, $h) = @$_; open my $i, "<", "$d/$n" or die "$n: $!";
      while (<$i>) { chomp; my ($k, $f) = split /\t/, $_, 2; $h->{$f} = $k } }
    open my $a, ">", "$d/add" or die $!; open my $x, ">", "$d/del" or die $!;
    for (sort keys %l) { print $a "$_\0" if ($r{$_} // "") ne $l{$_} }
    for (sort keys %r) { print $x "$_\0" unless exists $l{$_} }
    close $a or die $!; close $x or die $!;
    printf STDERR "sbx: uploading %d of %d files\n", scalar(grep { ($r{$_} // "") ne $l{$_} } keys %l), scalar keys %l' "$TMP"
  rxi "$ID" 'cat > ~/.sbx/del' < "$TMP/del"
  rx "$ID" "cd ~/$WORK && git init -q && xargs -0 rm -f -- < ~/.sbx/del"
  if [ -s "$TMP/add" ]; then
    # cp, not exec with stdin: several times faster for large uploads.
    COPYFILE_DISABLE=1 tar --no-xattrs --null -czf "$TMP/up.tgz" -T "$TMP/add"
    limit "$TRANSFER" daytona sandbox cp "$TMP/up.tgz" "$ID:$(rx "$ID" 'printf %s "$HOME"')/.sbx/up.tgz" </dev/null >/dev/null
    rx "$ID" "tar -xzf ~/.sbx/up.tgz -C ~/$WORK && rm ~/.sbx/up.tgz"
    rxi "$ID" 'cat > ~/.sbx/add' < "$TMP/add"
    rx "$ID" "cd ~/$WORK && git --literal-pathspecs add -A -f --pathspec-from-file=\$HOME/.sbx/add --pathspec-file-nul"
  fi
  rxi "$ID" "cat > ~/$WORK/.git/sbx-paths" < "$TMP/paths"
  rx "$ID" "cd ~/$WORK && git add -A && git -c user.name=sbx -c user.email=sbx@localhost commit -q --allow-empty -m base && git tag -f sbx-base >/dev/null"
}

up() { # sets ID; $1 = task | agent
  local mode=$1 image="" timeout=2h cpu="" memory="" user="" empty="" volume="" name="" args; shift
  args=()
  while [ $# -gt 0 ]; do
    case $1 in
      --image) image=$2; shift 2 ;;
      --timeout) timeout=$2; shift 2 ;;
      --cpu) cpu=$2; shift 2 ;;
      --memory) memory=$2; shift 2 ;;
      --user) user=$2; shift 2 ;;
      --name) name=$2; shift 2 ;;
      --label) args+=(--label "$2"); shift 2 ;;
      --volume) args+=(--volume "$2"); volume=1; shift 2 ;;
      --empty) empty=1; shift ;;
      *) die "unknown option $1" ;;
    esac
  done
  [ -n "$empty" ] || git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "not a git repository (use --empty)"
  # Wall-clock deadline instead of an idle timeout: a background job does not count as activity.
  args+=(--lifecycle-timeout "$timeout")
  if [ "$mode" = agent ]; then args+=(--persistent --on-lifecycle-timeout "$([ -n "$volume" ] && echo stop || echo pause)"); else args+=(--on-lifecycle-timeout delete); fi
  [ -z "$image" ]  || args+=(--image "$image")
  [ -z "$cpu" ]    || args+=(--cpu "$cpu" --cpu-max "$cpu")
  [ -z "$memory" ] || args+=(--memory "$memory" --memory-max "$memory")
  [ -z "$user" ]   || args+=(--user "$user")
  [ -n "$name" ] || name=sbx-$(date +%s)-$$-$RANDOM   # known name: an interrupted creation can be cleaned up
  args+=(--name "$name")
  CREATING=$name
  ID=$(limit 660 daytona sandbox create "${args[@]}" -o json </dev/null | jq -r '.id // empty')
  [ -n "$ID" ] || die "sandbox was not created"
  # An image made from a used sandbox may carry old job state.
  rx "$ID" "rm -rf ~/.sbx && mkdir -p ~/$WORK ~/.sbx && touch ~/.sbx/env && chmod 600 ~/.sbx/env"
  [ -z "$volume" ] || rx "$ID" 'touch ~/.sbx/volume'
  if [ -n "$empty" ]; then rx "$ID" "[ -f ~/$WORK/.git/sbx-paths ] || touch ~/.sbx/noupload"; else (upload); fi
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
    LIMIT=$LONG rx "$ID" "cd ~/$WORK && $*" ;;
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
  logs) LIMIT=$TRANSFER rx "$1" "base64 < ~/.sbx/${2:-out}" | base64 -d ;;   # exec output is decoded as text, base64 keeps bytes
  exec) LIMIT=$LONG rx "$1" "cd ~/$WORK && . ~/.sbx/env && $2" ;;
  diff)
    LIMIT=$TRANSFER rx "$1" "cd ~/$WORK && if [ -f ~/.sbx/noupload ]; then : > ~/.sbx/patch; else git add -A && git diff --cached --binary sbx-base > ~/.sbx/patch; fi && base64 < ~/.sbx/patch" | base64 -d ;;
  get)
    case $2 in /*) src=$2 ;; *) src=$(rx "$1" 'printf %s "$HOME"')/$2 ;; esac   # cp accepts absolute paths only
    limit "$TRANSFER" daytona sandbox cp "$1:$src" "$3.part" </dev/null >/dev/null && mv "$3.part" "$3" ;;
  collect)
    [ $# -ge 2 ] || die "usage: collect ID DIR [SEC]"
    code=0; "$0" wait "$1" "${3:-540}" >/dev/null || code=$?
    case $code in 124|125) [ "$(rx "$1" 'cat ~/.sbx/exit 2>/dev/null' || true)" = "$code" ] || exit "$code" ;; esac
    # Keep earlier results until everything is here; any failure leaves the sandbox alone.
    mkdir -p "$2"; "$0" logs "$1" > "$2/out.part"; "$0" logs "$1" err > "$2/err.part"; "$0" diff "$1" > "$2/patch.part"
    for f in out err patch; do mv "$2/$f.part" "$2/$f"; done; echo "$code" > "$2/exit"
    if [ "$code" = 0 ]; then did=deleted; remove "$1" >/dev/null || did=''; else did=$(halt "$1") || did=''; fi
    [ -n "$did" ] || { echo "sbx: exit $code, saved to $2, but sandbox $1 IS STILL RUNNING and billed: remove it" >&2; exit 123; }
    echo "exit $code, saved to $2, sandbox $did: $1"
    exit "$code" ;;
  ls)
    limit "$LIMIT" daytona sandbox list --all </dev/null \
      | jq -r --arg l "${1:-}" '.items[] | select($l == "" or ((.labels // {})[$l | split("=")[0]] == ($l | split("=")[1:] | join("=")))) | [.id, .status, .name] | @tsv' \
      | { while IFS=$(printf '\t') read -r i st name; do {
            job=-; [ "$st" != running ] || job=$(LIMIT=30 rx "$i" 'if [ -f ~/.sbx/exit ]; then echo "done, exit $(cat ~/.sbx/exit)"; elif [ -f ~/.sbx/job.sh ]; then echo working; else echo "no job"; fi' 2>/dev/null) || job=unreachable
            printf '%s\t%s\t%s\t%s\n' "$i" "$st" "$name" "$job"; } & done; wait; } ;;
  down)
    rc=0; for i in "$@"; do if remove "$i" >/dev/null; then echo "deleted $i"; else echo "sbx: could not delete $i" >&2; rc=1; fi; done
    exit "$rc" ;;
  *) usage; [ "$cmd" = help ] || [ "$cmd" = --help ] || exit 2 ;;
esac
