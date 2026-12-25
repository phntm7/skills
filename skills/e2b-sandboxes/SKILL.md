---
name: e2b-sandboxes
description: >
  Run work in E2B cloud sandboxes from a local agent: offload builds, tests, scripts,
  scraping or browser checks, and run Claude Code or Codex remotely, one or many in
  parallel. Use when asked to use E2B, move a heavy or risky task to the cloud, or
  start, steer, fork and collect results from remote agents on E2B.
---

# E2B Sandboxes

Last verified: 2026-12-25 (`@e2b/cli` 2.26.2, `e2b` SDK 2.68.0)

An E2B sandbox is a temporary Linux VM that starts in about a second. You create it,
run shell commands in it, copy results out, and pause or kill it. E2B has no task
queue, scheduler or agent manager: the local agent does that part.

A new sandbox holds nothing from the local machine: no repository, keys, skills or
agent instructions. Upload what the task needs. E2B bills compute only; model usage is
billed by the model provider or counted against the user's subscription.

## Setup

- CLI: `npm install -g @e2b/cli`, or `mise use -g npm:@e2b/cli`.
- Auth: `E2B_API_KEY` in the environment, from the E2B console. Check with
  `e2b sandbox list`.
- `scripts/sbx.sh` wraps the steps below and needs `jq`, `perl` and `curl`. Run it from the project's git repository.
  Its path is relative to this skill's directory.

## Choose a pattern

- **Offload a task.** The local agent thinks, the sandbox executes. Fits builds, test
  suites, data processing, untrusted code and browser checks. No model credentials
  leave the machine.
- **Remote agent.** Claude Code or Codex runs inside the sandbox and works alone. Fits
  long tasks, several attempts at once, or work that must continue while the local
  machine sleeps. Read `references/remote-agents.md` first.

## Offload a task

One shot: create, upload, run, stream output, kill, return the command's exit code.

```bash
sbx.sh run -- 'npm ci && npm test'
sbx.sh run --template base --empty -- 'curl -s https://example.com | wc -c'
```

Upload covers the whole repository in its current state: tracked files and untracked
files that `.gitignore` does not exclude. Submodules are skipped. **A secret that is
tracked, or untracked and not ignored, is uploaded too.** Check with `sbx.sh files`
before the first upload. `--empty` uploads nothing.

Keep the sandbox for several steps, long jobs or result files:

```bash
id=$(sbx.sh up --timeout 3600)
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

If `up` or `run` is interrupted during creation, check the sandbox list: a new sandbox
may be left over.

## Raw CLI

```bash
e2b sandbox create claude --detach --timeout 3600 --lifecycle.ontimeout pause --lifecycle.autoresume
e2b sandbox exec -c /home/user/work -e KEY=value <id> 'npm test' </dev/null
e2b sandbox exec -b <id> 'long-command > ~/out.log 2>&1' </dev/null
e2b sandbox pause|resume|kill <id>
e2b sandbox fork -n 3 --timeout 3600 <id>
e2b sandbox list -f json -s running,paused
e2b sandbox logs|metrics <id>
```

- Put `exec` options before the ID. The exit code is passed through.
- Add `</dev/null` to `exec` unless you pipe data in. With an open non-terminal stdin
  it waits forever.
- `exec` output is decoded as text and corrupts binary files. Use `sbx.sh get`,
  base64 or the SDK `files` API. Piping binary data in works, but only at about 0.2 MB/s:
  move large files with the SDK `files` API.
- `create` without `--detach` opens a terminal and kills the sandbox on exit.
- Pass variables on each `exec` with `-e`; `create` does not store them.
- SDK `commands.run` stops after 60 s by default. Set `timeoutMs: 0` for long commands.

## Lifecycle and cost

- The default timeout is 5 minutes, then the sandbox is **killed** with its files. A
  running command does not extend it. For anything you need to keep, set a longer
  `--timeout` and `--lifecycle.ontimeout pause`, as `sbx.sh up` does.
- Pause saves files and memory, including running processes. Resume takes about a
  second. With auto-resume, the next `exec` wakes the sandbox.
- A paused sandbox costs no compute and is kept until you kill it.
- Hobby plan: 1 hour of continuous running (a pause resets it), up to 8 vCPU and 8 GiB
  per sandbox. The docs list 10 concurrent sandboxes; some accounts get more, and the
  console shows the real number. Pro (150 USD/month): 24 hours and higher limits.
- Compute: about 0.0504 USD per vCPU-hour and 0.0162 USD per GiB-hour of RAM. 2 vCPU
  with 2 GiB is about 0.13 USD/hour; 8 vCPU with 8 GiB about 0.53 USD/hour.
- Trial credit can expire; the billing page shows the date. Without a payment method,
  work stops when credit runs out. With one, set the monthly spending limit on the
  console's Limits page before a large fan-out.

## References

- `references/remote-agents.md`: subscription login, starting and steering Claude Code
  or Codex, parallel agents, merging results.
- `references/environments.md`: templates, custom images, browser, public URLs, Docker,
  network rules, secrets, sharing files between sandboxes.

## Finish

1. Stop paying as soon as a job ends, not when the whole batch is done: a finished
   sandbox costs as much as a working one. Copy out the patch, logs and files first.
2. Kill the sandboxes you created, or tell the user which paused ones remain and why.
3. Run `e2b sandbox list -s running,paused` to confirm; the default hides paused ones. Never use `kill --all` on a shared account: it
   also removes sandboxes that belong to other work.
