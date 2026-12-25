---
name: daytona-sandboxes
description: >
  Run work in Daytona cloud sandboxes from a local agent: offload builds, tests,
  scripts, scraping or browser checks, and run Claude Code or Codex remotely, one or
  many in parallel. Use when asked to use Daytona, move a heavy or risky task to the
  cloud, or start, steer, fork and collect results from remote agents on Daytona.
---

# Daytona Sandboxes

Last verified: 2026-12-25 (`daytona` CLI 2.19.0, platform v2)

A Daytona sandbox is a temporary Linux machine that starts in seconds. You create it,
run commands in it, copy results out, and pause or delete it. Daytona has no task queue
or agent manager: the local agent does that part.

A new sandbox holds nothing from the local machine: no repository, keys, skills or
agent instructions. Upload what the task needs. Daytona bills compute and storage only;
model usage is billed by the model provider or counted against the user's subscription.

## Setup

- CLI: `brew install daytonaio/cli/daytona`. This skill needs version 2.x
  (`daytona --version`).
- Auth: `DAYTONA_API_KEY` in the environment, from the Daytona dashboard. Check with
  `daytona whoami`. `daytona billing` and `daytona project budget`, reading included,
  refuse an API key: the user must run `daytona login`.
- `scripts/sbx.sh` wraps the steps below and needs `jq` and `perl`. Run it from the project's git
  repository. Its path is relative to this skill's directory.
- The default image has Python, git and tmux, but no Node, Claude Code, Docker or
  browser. Build the bundled image once per organization:

```bash
daytona image build agent-workspace --context <skill-dir>/assets
```

## Choose a pattern

- **Offload a task.** The local agent thinks, the sandbox executes. Fits builds, test
  suites, data processing, untrusted code and browser checks. No model credentials
  leave the machine.
- **Remote agent.** Claude Code or Codex runs inside the sandbox and works alone. Fits
  long tasks, several attempts at once, or work that must continue while the local
  machine sleeps. Read `references/remote-agents.md` first.

## Offload a task

One shot: create, upload, run, stream output, delete, return the command's exit code.

```bash
sbx.sh run --image agent-workspace -- 'npm ci && npm test'
sbx.sh run --image agent-workspace --cpu 4 --memory 16384 -- 'npm run build'
sbx.sh run --empty -- 'python3 -c "print(2**100)"'
```

Upload covers the whole repository in its current state: tracked files and untracked
files that `.gitignore` does not exclude. Submodules are skipped. **A secret that is
tracked, or untracked and not ignored, is uploaded too.** Check with `sbx.sh files`
before the first upload. `--empty` uploads nothing.

Keep the sandbox for several steps, long jobs or result files:

```bash
id=$(sbx.sh up --image agent-workspace --timeout 4h)
sbx.sh start "$id" 'npm ci && npm run build'   # background job
sbx.sh wait "$id"                              # returns the job's exit code
sbx.sh logs "$id"                              # or: logs "$id" err, status "$id"
sbx.sh diff "$id" > result.patch               # changed files as a patch
git apply --check result.patch
sbx.sh get "$id" work/dist/report.pdf report.pdf
sbx.sh down "$id"
```

`wait` returns 124 while the job is still running (call it again) and 125 when the
sandbox cannot be reached. A sandbox runs one `start` job at a time. For parallel work
use one sandbox per job.

`sbx.sh collect "$id" out/` replaces the last steps: it waits, saves output and patch, and
deletes the sandbox, or pauses it if the job failed. `sbx.sh ls` shows every sandbox and whether its job is done. For more
than a few sandboxes, or a repository too big to upload each time, follow "Many agents"
in `references/remote-agents.md`.

## Raw CLI

```bash
daytona sandbox create --image agent-workspace --persistent --lifecycle-timeout 4h --on-lifecycle-timeout pause
daytona sandbox exec <id> --cwd /root/work --env KEY=value --shell -- 'npm test'
daytona sandbox cp report.csv <id>:/root/report.csv     # and back; -r for folders
daytona sandbox pause|resume <id>
daytona sandbox fork <id> --name attempt-2
daytona image capture <id> --name my-project-1          # disk of a prepared sandbox as an image
daytona sandbox list
daytona sandbox delete <id> -y
daytona docs --full                                     # full CLI manual
```

- Output is JSON when piped; errors are JSON on stderr. `exec` passes the exit code
  through.
- Without `--shell`, `exec` runs the words as one program: no pipes, `&&` or `~`.
- `exec` stops waiting after 10 minutes unless you set `--timeout`.
- Move large files with `cp`. Piping them into `exec` is several times slower.
- `cp` needs absolute sandbox paths. `cp -r` also copies ignored files such as `.env`;
  `sbx.sh` does not.
- Memory is in MiB. One Daytona core is usually two vCPUs, so `nproc` shows twice the
  number.

## Lifecycle and cost

- **Ephemeral** (default): deleted with its files when it times out.
- **Persistent** (`--persistent`): can pause, resume and fork. By default it pauses
  after 5 minutes without activity.
- **A background process does not count as activity.** With an idle timeout, a sandbox
  pauses while an agent is still working. For background jobs set
  `--lifecycle-timeout`, a wall-clock limit, as `sbx.sh` does.
- Pause saves files and memory, and processes continue after resume. Unlike a delete,
  it still bills disk and saved memory.
- **A sandbox with a volume cannot pause or fork.** It can only stop: files stay, running
  processes end. `sbx.sh up --volume` therefore stops at the time limit, so set
  `--timeout` well above the expected duration.
- Starter plan: up to 100 concurrent sandboxes, up to 64 cores, 128 GiB RAM and 512 GiB
  disk each, 24 hours per session. An organization can have lower limits;
  `daytona org limits` shows the real values.
- Compute: from about 0.071 USD per core-hour and 0.0113 USD per GiB-hour of RAM. Newer
  CPU types cost more. Persistent disk, images and volumes: about 0.000108 USD per
  GiB-hour. A sandbox pays for the larger of its guaranteed and used resources.
  Twenty sandboxes with 2 cores and 16 GiB cost about 6.4 USD per hour, busy or idle.
- The wallet is prepaid. To cap spending, keep automatic top-up off: when the balance
  reaches zero, the organization is suspended until it is funded.
  `daytona project budget set --monthly-usd <amount>` limits one project. When a budget
  is reached, running sandboxes are deleted after a grace period, so copy results out
  in time.

## References

- `references/remote-agents.md`: subscription login, starting and steering Claude Code
  or Codex, parallel agents, merging results.
- `references/environments.md`: images, browser, public URLs, Docker, network rules,
  secrets, volumes, the older v0 platform.

## Finish

1. Stop paying as soon as a job ends, not when the whole batch is done: a finished
   sandbox costs as much as a working one. Copy out the patch, logs and files first.
2. Delete the sandboxes you created, or tell the user which ones remain and why.
3. Run `daytona sandbox list` to confirm. Leave sandboxes you did not create alone.
