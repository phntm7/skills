# Instruction files per client

Last verified: 2026-12-15 (Claude Code 2.1.346 docs, Codex docs, OpenCode
docs, Antigravity agy 1.5.27 built-in `agy-customizations` skill).

## Claude Code

- Reads `AGENTS.md` and `.claude/AGENTS.md` from the working directory and its
  ancestors since v2.1.277 (built-in plugin `cc-plugin-agents-md@builtin`;
  before v2.1.285 its ID was `agents-md@builtin`). A subdirectory's
  `AGENTS.md` loads when Claude reads a file there.
- `instructionFiles` modes (`/config` → Project instructions, or user settings
  `pluginConfigs."cc-plugin-agents-md@builtin".options.instructionFiles`;
  project and local settings files ignore it):
  - `claude-md-or-agents-md` (default): `AGENTS.md` only when no `CLAUDE.md`,
    `.claude/CLAUDE.md` or `CLAUDE.local.md` exists in cwd or above.
    `~/.claude/CLAUDE.md`, managed files and `.claude/rules/` don't count.
  - `claude-md-and-agents-md`: both, `CLAUDE.md` first; an `AGENTS.md` already
    imported or symlinked is not read twice.
  - `claude-md`: `CLAUDE.md` only. `managed-only`: managed files and auto
    memory only.
- Traps: adding `CLAUDE.local.md` in default mode hides `AGENTS.md`; a stray
  ancestor `CLAUDE.md` does the same for every repo below it. A `CLAUDE.md`
  that says in words "read AGENTS.md" loads nothing — use `@AGENTS.md`. A
  `SessionStart` hook that prints `AGENTS.md` now duplicates it.
- Never read: `AGENTS.local.md`, `AGENTS.override.md`, files under `.agents/`.
- Native support is absent before v2.1.277, with the plugin disabled, and
  sometimes in the first session after upgrading; an `@AGENTS.md` import
  covers those.
- `@path` imports expand in both file types and still cost context. Block-level
  HTML comments in `CLAUDE.md` are stripped before injection (maintainer
  notes). `claudeMdExcludes` skips ancestor files in monorepos. Path-scoped
  rules: `.claude/rules/*.md` with `paths` frontmatter. Target under 200 lines
  per file.
- Auto memory (`~/.claude/projects/<project>/memory/`) is separate from
  user-written files.

## Codex

- Global: `$CODEX_HOME` (default `~/.codex`) `AGENTS.override.md`, else
  `AGENTS.md`.
- Project: walks from the project root (usually Git root) down to cwd; per
  directory `AGENTS.override.md`, then `AGENTS.md`, then names in
  `project_doc_fallback_filenames` — one file per directory, concatenated
  root-down so closer files win.
- Stops adding files at `project_doc_max_bytes` (32 KiB default); excess is
  silently dropped.
- Check what loaded: `codex -c log_dir=./.codex-log`, then read
  `./.codex-log/codex-tui.log`, or ask Codex to summarize its instructions.

## OpenCode

- Project: every `AGENTS.md` from the workspace up to home (or project root);
  a directory without one falls back to its `CLAUDE.md`.
- Global: `~/.config/opencode/AGENTS.md`, else `~/.claude/CLAUDE.md`.
- `instructions` in config adds files, globs or URLs after `AGENTS.md`.
  `OPENCODE_DISABLE_CLAUDE_CODE_PROMPT=1` skips all `CLAUDE.md` files.
- Files are concatenated; conflicts are not resolved for you.

## Antigravity

- Rules: `GEMINI.md` and `AGENTS.md` in every directory from cwd up to the repo
  root, plus `.agents/rules/*.md` (also `.agent/`, `_agents/`, `_agent/`).
  Always active for their directory; optional leading YAML `description`.
- Global customization root: `~/.gemini/config/` (`skills/`, `plugins/`,
  `mcp_config.json`, `hooks.json`). Global rules ship most cleanly as a plugin
  (`~/.gemini/config/plugins/<name>/rules/AGENTS.md`).
- Limits: 24,000 bytes per rule file (after `@[label](path)` includes,
  truncated on line boundaries); always-on and global rules share a
  20,000-token budget, over which rules are demoted to file-path pointers.
- Rules are deduplicated by resolved path. Lifecycle commands go in
  `hooks.json`.

## Sources

- https://agents.md/
- https://code.claude.com/docs/en/memory
- https://learn.chatgpt.com/docs/agent-configuration/agents-md
- https://opencode.ai/docs/rules/
- `~/.gemini/antigravity/builtin/skills/agy-customizations/` (SKILL.md, docs/rules.md, docs/plugins.md)
