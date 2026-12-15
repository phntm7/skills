# Agent history locations

Last verified: 2026-12-15 on macOS (Claude Code 2.1.346, codex-cli 0.177.4,
opencode v2.5.1, Antigravity CLI `agy` 1.5.27). Storage formats change
between releases; if a path or column is missing, look around the same
home directory and note the change in the report.

Open live SQLite stores read-only (`sqlite3 -readonly <db>`), because the
agents may be writing to them. If that fails with "unable to open database
file", use `sqlite3 "file:<db>?immutable=1"`.

Start from the index (titles, cwd, first prompt, dates) and open individual
transcripts only to confirm a candidate.

## Claude Code

- **Sessions**: `~/.claude/projects/<encoded-cwd>/<session-id>.jsonl`.
  `<encoded-cwd>` is the absolute cwd with `/` and `.` replaced by `-`
  (worktrees get their own folder, e.g. `-Users-me--t3-worktrees-<repo>-...`).
  Subagent transcripts: `<session-id>/subagents/*.jsonl`.
- **Record shape**: one JSON object per line; `type` is `user`,
  `assistant`, `attachment`, `custom-title`, `last-prompt`, etc. Useful
  fields: `cwd`, `gitBranch`, `sessionId`, `timestamp`, `isSidechain`,
  `message.content`. Compaction: `subtype: "compact_boundary"` and the
  following `isCompactSummary: true` record.
- **Prompt index**: `~/.claude/history.jsonl`, keys `display`,
  `timestamp`, `project`, `sessionId`. Fastest way to list user prompts by
  project.
- **Memory and instructions**: `~/.claude/CLAUDE.md`, `~/.claude/rules/`,
  auto memory `~/.claude/projects/<encoded-cwd>/memory/`, project
  `CLAUDE.md` / `.claude/CLAUDE.md` / `CLAUDE.local.md`.
- **Assets**: `~/.claude/skills/`, `~/.claude/commands/`,
  `~/.claude/agents/`, `~/.claude/plugins/`; project `.claude/`.

## Codex

- **Index**: `~/.codex/state_5.sqlite` (number may change), table
  `threads`: `cwd`, `title`, `first_user_message`, `git_origin_url`,
  `git_branch`, `created_at`, `source`, `model`, `rollout_path`,
  `archived`. Filter by `cwd` or `git_origin_url` for project scope.
  `~/.codex/session_index.jsonl` (`id`, `thread_name`, `updated_at`) is a
  lighter list.
- **Sessions**: `~/.codex/sessions/YYYY/MM/DD/rollout-*.jsonl`, plus
  `~/.codex/archived_sessions/`. First line `type: "session_meta"` with
  `payload.cwd`, `cli_version`, `source`. User prompts: `event_msg` with
  `payload.type: "user_message"`; compaction: `"compacted"`; turn ends:
  `"task_complete"`. `response_item` lines hold model messages and tool
  calls.
- **Prompt history**: `~/.codex/history.jsonl` (`session_id`, `ts`,
  `text`).
- **Memory and instructions**: `~/.codex/AGENTS.md`, `~/.codex/memories/`,
  `~/.codex/config.toml`, project `AGENTS.md` / `AGENTS.override.md`.
- **Assets**: `~/.codex/skills/`, `~/.codex/prompts/`, `~/.codex/rules/`,
  shared `~/.agents/skills/`.

## OpenCode

- **Store**: `~/.local/share/opencode/opencode.db` (one SQLite DB for all
  projects; large, with a live WAL). There is no `storage/` JSON tree in
  this version.
- **Tables**: `session_v2` (`id`, `directory`, `title`, `agent`, `model`
  JSON, `parent_id`, `time_created` in ms, `cost`, token counts),
  `session_message` (`session_id`, `type`, `seq`, `data` JSON),
  `session_part` (`session_id`, `message_id`, `type` = `text` / `tool` /
  `reasoning`, `data` JSON), `project` (`worktree`, `name`), `worktree`.
- **Project filter**: `session_v2.directory` under the project root.
  Example:
  `sqlite3 -readonly ~/.local/share/opencode/opencode.db "select id, directory, title, datetime(time_created/1000,'unixepoch') from session_v2 where directory like '%/<repo>%' order by time_created desc"`.
- **Instructions and assets**: `~/.config/opencode/AGENTS.md`,
  `opencode.jsonc`, `commands/`, `plugins/`; project `AGENTS.md`,
  `opencode.json(c)`, `.opencode/`. No built-in durable memory; check
  plugins and MCP servers.

## Antigravity

Two homes: the IDE/app at `~/.gemini/antigravity/` and the CLI (`agy`) at
`~/.gemini/antigravity-cli/`. Check both.

- **Index**: `conversation_summaries.db` in each home, table
  `conversation_summaries`: `conversation_id`, `title`, `preview`,
  `workspace_uris` (JSON list of `file://` URIs; use for project filter),
  `step_count`, `last_modified_time`, `last_user_input_time`. The IDE DB
  also has an FTS table whose `conversations_fts_content` columns `c13` /
  `c14` hold user / agent text (`c0` = conversation id); in the CLI DB
  those columns were empty.
- **CLI prompts**: `~/.gemini/antigravity-cli/history.jsonl`, keys
  `display`, `timestamp` (ms), `workspace`.
- **Plans**: `brain/<conversation-id>/task.md` and
  `implementation_plan.md` in each home: readable summaries of what the
  agent was asked to do.
- **Gap**: full transcripts are binary protobuf: IDE
  `conversations/<id>.pb`, CLI `conversations/<id>.db` (SQLite whose
  `steps.step_payload` is protobuf). Not parsed; rely on the index,
  prompts and `brain/` files, and state the gap in the report.
- **Instructions and assets**: `~/.gemini/config/AGENTS.md`,
  `~/.gemini/config/skills/`, `~/.gemini/config/config.json` (plugins),
  `~/.gemini/antigravity/knowledge/`, `~/.gemini/commands/`,
  `mcp_config.json`.
- `~/.gemini/tmp/<hash>/chats/` and `~/.gemini/history/` belong to the
  older Gemini CLI; include only if the user asks.
