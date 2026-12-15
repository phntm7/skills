# Agents matrix

Verified 2026-12-15 against the agent table in skills 1.10.1
(`dist/_chunks/list-state.mjs`); the CLI knows ~79 agents. Pass the id to
`-a`. Project paths are relative to the repo, global paths to `$HOME`
(`~/.config` follows `XDG_CONFIG_HOME`).

## Ids and paths

- `claude-code` — `.claude/skills/` / `~/.claude/skills/`
- `codex` — `.agents/skills/` / `~/.agents/skills/`
- `opencode` — `.agents/skills/` / `~/.config/opencode/skills/`
- `antigravity` — `.agents/skills/` / `~/.gemini/config/skills/` (detected
  by `~/.gemini/antigravity`)
- `antigravity-cli` — `.agents/skills/` / `~/.gemini/config/skills/`
  (detected by `~/.gemini/antigravity-cli`)
- `gemini-cli` — `.agents/skills/` / `~/.gemini/skills/`
- `cursor` — `.agents/skills/` / `~/.cursor/skills/`
- `github-copilot` — `.agents/skills/` / `~/.copilot/skills/`
- `windsurf` — `.windsurf/skills/` / `~/.codeium/windsurf/skills/`
- `openhands` — `.openhands/skills/` / `~/.openhands/skills/`

Many agents share the project dir `.agents/skills/`, so a project install
for one of them is visible to the others. Paths and ids change between
releases; confirm with `skills ls -g --json` after an install, or grep the
agent table in the installed package.

## Targeting

- No `-a`: the agents selected last time, else the detected ones.
- `-a claude-code codex`: only those.
- `-a '*'` or `--all` (`--skill '*' --agent '*' -y`): every known agent,
  installed or not — litters unrelated dirs.

## Feature support (high level)

- `SKILL.md` + frontmatter: all agents.
- `allowed-tools`: most agents.
- `context: fork`, `disable-model-invocation`: Claude Code only.
- Hooks: Claude Code, Cline, Kiro CLI.

## Discovery inside a source repo

`skills add <source>` looks for skills at the repo root `SKILL.md`,
`skills/` (plus `.curated/`, `.experimental/`, `.system/`), agent dirs such
as `.claude/skills/` and `.agents/skills/`, and Claude plugin manifests
(`.claude-plugin/marketplace.json`, `plugin.json`), then falls back to a
recursive search. `--full-depth` forces the recursive search even when a
root `SKILL.md` exists.
