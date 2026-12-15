---
name: skills-manage
description: >
  Use when discovering, installing, removing, updating, running, or scaffolding
  Agent Skills with the `skills` CLI; it applies correct scope, agent targeting
  (Claude Code, Codex, OpenCode, Antigravity), telemetry, and lockfile workflows.
---

# Skills Manage

Last verified: 2026-12-15 (skills 1.10.1).

Drives the `skills` CLI (vercel-labs/skills) to find, install, run, update,
remove and scaffold Agent Skills. Call the local binary `skills`, not `npx
skills`: npx may resolve another version. If `skills --version` fails, ask
before installing it (`mise use -g npm:skills` when mise is in use, else the
user's global package manager) — it changes shared global state.

`skills --help` is the authoritative surface; the notes below cover what it
doesn't say.

## Commands

- **List**: `skills ls [--json]` (project), `skills ls -g`, `-a <agent>` to
  filter.
- **Find**: `skills find <keywords> [--owner <owner>]`; install counts on
  https://skills.sh/.
- **Preview a source**: `skills add <source> --list`.
- **Install selected skills**: `skills add <source> --skill <a> <b> -a
  <agents>` (+ `-g` for user-level, `--copy` to copy instead of symlink,
  `--rename <name>` for one skill).
- **Run once without installing**: `skills use <source>@<skill>` prints the
  generated prompt; `--agent claude-code|codex` launches that agent with it.
- **Check for updates (read-only)**: `skills check [-g|-p] [--source <src>]`.
- **Update**: `skills update [<names>] -g` or `-p`.
- **Remove**: `skills rm <name> [-g] [-a <agents>]`.
- **Project lockfile**: `skills install` restores from `skills-lock.json`
  (`--dry-run`, `--frozen-lockfile`, default in CI); `skills sync` wires
  skills from `node_modules` into agent dirs (`--dry-run`). The old
  `experimental_install`/`experimental_sync` names still work as aliases.
- **Scaffold**: `skills init <name>`; author the content with the
  `skill-create` skill.

Sources for `add`/`use`: `owner/repo`, a GitHub URL or `/tree/<ref>/<path>`
subpath, `git@github.com:owner/repo.git`, a local path, or a Notion skill
page URL.

## Scope

- Project (default): `.claude/skills/`, `.agents/skills/` in the repo; ships
  with the repo.
- Global (`-g`): user-level dirs, applies everywhere.

Use `-g` when the user asks for a personal or machine-wide install, or is
reinstalling their own skills repo (`git@github.com:phntm7/skills.git`),
which they keep global. Otherwise follow the project default; if scope is
unclear, ask rather than writing to shared user-level state.

## Agent targeting

Name agents explicitly. Without `-a` the CLI uses the agents selected last
time, else the detected ones; `-a '*'` and `--all` write to all ~79 known
agents, installed or not.

The user's agents and their ids:

- `claude-code` — `.claude/skills/`, global `~/.claude/skills/`.
- `codex` — `.agents/skills/`, global `~/.agents/skills/`.
- `opencode` — `.agents/skills/`, global `~/.config/opencode/skills/`.
- `antigravity` (IDE) and `antigravity-cli` — `.agents/skills/`, global
  `~/.gemini/config/skills/`.

Other ids and paths: [references/agents-matrix.md](references/agents-matrix.md).

## Updates

- In 1.10.x `skills check` only reports outdated skills (with a compare
  URL) and project skills that differ from `skills-lock.json`; it installs
  nothing and exits 1 when something is outdated. In 1.7.x `check`
  dispatched to `update` and rewrote skills — on an older CLI, compare
  `skills ls -g --json` with the source instead.
- `skills update` cannot target agents: it reinstalls each changed skill to
  the agents selected last time, else every detected agent. Without `-g`/`-p` it prompts for scope (`-y`
  auto-picks project inside a project). To refresh for chosen agents only,
  re-run `skills add <recorded-source> --skill <name> -g -a <agents>`; the
  source is in `~/.agents/.skill-lock.json` (global) or `skills-lock.json`.
- `--prune` removes project skills deleted upstream and `--discover`
  installs new ones from tracked sources; pass them only when asked.
- With `--copy` installs, destination edits are overwritten on update; with
  symlinks, edit the source repo, not the destination.

## Third-party skills

A skill is a prompt (and often scripts) that an agent will follow, so read
what you fetch before it runs:

- Before recommending or installing, open the source `SKILL.md` and any
  `scripts/`; prefer known publishers and widely installed skills.
- Before piping `skills use` output into an agent, read the printed prompt.
- The CLI checks skills against the skills.sh security audit; pass
  `--bypass-audit` only when the user explicitly accepts a flagged skill.
- Present the name, purpose, source and exact install command; install only
  after the user agrees.

## Examples

```bash
# Preview, then install two named skills globally for Claude Code and Codex
skills add vercel-labs/agent-skills --list
skills add vercel-labs/agent-skills --skill web-design-guidelines vercel-react-best-practices \
  -g -a claude-code -a codex

# Reinstall selected skills from the user's private repo for all four of their agents
DISABLE_TELEMETRY=1 skills add git@github.com:phntm7/skills.git \
  --skill web-search-router skills-manage -g -a claude-code codex opencode antigravity -y

# Read-only update check, then update one global skill
skills check -g
skills update -g vercel-react-best-practices

# Remove one skill from global scope
skills rm -g vercel-react-best-practices
```

Use `-y` only when the user wants non-interactive runs; keep `rm` and
`update` interactive otherwise.

## Done

`skills ls -g --json` (or `skills ls --json`) lists the expected skills for
the targeted agents, and one target path exists, e.g.
`test -f ~/.claude/skills/<name>/SKILL.md`.

## References

- [references/agents-matrix.md](references/agents-matrix.md) — agent ids,
  install paths, discovery locations.
- [references/telemetry-and-private-repos.md](references/telemetry-and-private-repos.md)
  — telemetry opt-out, private-repo auth.
- CLI: https://github.com/vercel-labs/skills, https://www.skills.sh/docs/cli
