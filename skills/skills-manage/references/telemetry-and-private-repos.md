# Telemetry and private repos

Verified 2026-12-15 against skills 1.10.1.

## Telemetry

The CLI sends usage events to `skills.sh` (skill names, source, agents,
skill file paths). In 1.10.1 the install event for `add` is sent only when
the source resolves as public, but other events (update, sync) are not
gated that way.

Opt-out: any non-empty value of `DISABLE_TELEMETRY` or `DO_NOT_TRACK`
other than `0`/`false`. There is no `skills telemetry` subcommand. CI
detection (`CI`, `GITHUB_ACTIONS`, …) changes lockfile defaults, not
telemetry, so set the variable in CI too.

- One-off: `DISABLE_TELEMETRY=1 skills add ...`
- Persistent: `export DISABLE_TELEMETRY=1` in `~/.zshenv`.

Use it for every private-repo operation.

## Private repos

`skills add` clones with the local `git` (`GIT_TERMINAL_PROMPT=0`).
`GITHUB_TOKEN`/`GH_TOKEN` are used for GitHub API tree lookups and rate
limits, not injected into the clone, so git itself must already be
authenticated:

- **SSH** (preferred when a key is loaded): `git@github.com:<owner>/<repo>.git`;
  check with `ssh -T git@github.com`.
- **HTTPS via gh**: `gh auth login`, then `gh auth setup-git`.
- **Credential helper**: `osxkeychain` / `manager`; on CI use the runner's
  authenticated checkout or an ephemeral helper that reads the token from an
  env var, never a token written to disk.

```bash
DISABLE_TELEMETRY=1 skills add git@github.com:<owner>/<repo>.git --list
DISABLE_TELEMETRY=1 skills add git@github.com:<owner>/<repo>.git \
  --skill <name> <name> -g -a claude-code codex opencode antigravity
```

List first, then install the skills the user picked. Add `-y` only when the
user wants a non-interactive run.

If an install fails, re-run with `--list` to confirm the repo exposes the
expected names, then check `skills ls -g --json`.
