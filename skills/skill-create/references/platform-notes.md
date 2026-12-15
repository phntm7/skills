# Platform Notes

Last verified: 2026-12-15 (skills 1.10.1, agy 1.5.27).

Portable baseline: a folder with `SKILL.md` (`name`, `description`), optional
`references/`, `scripts/`, `assets/`, and no platform-only frontmatter unless
needed.

## Codex

- Discovers `.agents/skills` in repos and user-level skill dirs; this repo
  ships `skills/` through `.codex-plugin/plugin.json` (`"skills": "./skills/"`).
- Reads `name`, `description` and path for discovery; loads `SKILL.md` on use.
- `agents/openai.yaml`: UI metadata, icons, brand color, `default_prompt`
  (`$skill-name` is the explicit mention form), tool dependencies, and
  `policy.allow_implicit_invocation: false` for user-invoked skills.

## Claude Code

- Personal `~/.claude/skills/`, project `.claude/skills/`, plugin `skills/`
  (invoked with the plugin namespace, here `phntm`).
- Extra fields: `allowed-tools`, `disable-model-invocation`, `user-invocable`,
  `context`, `agent`, hooks, model/effort. Add only when needed.
- `disable-model-invocation: true` hides the skill from the model; only
  `/skill-name` reaches it. Pair with the Codex policy flag.

## OpenCode

- Loads `.opencode/skills/`, `~/.config/opencode/skills/`, and also
  `.claude/skills/` and `.agents/skills/`.
- Recognizes `name`, `description`, `license`, `compatibility`, `metadata`;
  ignores unknown fields. Invoked through the built-in `skill` tool.

## Antigravity

- Workspace: `.agents/skills/<name>/SKILL.md` (also `.agent/`, `_agents/`,
  `_agent/`), found walking from cwd up to the repo root.
- Global: `~/.gemini/config/skills/<name>/SKILL.md`.
- Declared: `skills.json` in `.agents/` or `~/.gemini/config/` lists extra
  directories (`entries[].path`, each scanned one level deep; `include_only`,
  `exclude` patterns; `inherits` other configs). Relative paths resolve from
  the repo root.
- Precedence on name clash: workspace > workspace `skills.json` > global dir >
  built-in > global `skills.json`.
- Only `name` and `description` load until the skill is activated. Plugins
  (`plugins/<name>/plugin.json` with `skills/`, `rules/`, `hooks.json`,
  `mcp_config.json`) bundle several customizations.

## skills CLI

- Installed binary: `skills` (check `skills --version`); prefer it over
  `npx skills`.
- `skills add . --list` checks discovery; `-g` installs globally; `-a` agent
  IDs include `codex`, `claude-code`, `opencode`, `antigravity`
  (global → `~/.gemini/config/skills`, project → `.agents/skills`), `pi`.
- `skills init <name>` scaffolds a bare `SKILL.md`; `skills use
  <pkg>@<skill>` prints a one-off prompt without installing.
- Telemetry: prefix private operations with `DISABLE_TELEMETRY=1` (or set
  `DO_NOT_TRACK=1`).

## Sources

- https://developers.openai.com/codex/skills/
- https://code.claude.com/docs/en/skills
- https://opencode.ai/docs/skills/
- `~/.gemini/antigravity/builtin/skills/agy-customizations/` (SKILL.md, docs/skills.md, docs/json_configs.md)
- https://www.skills.sh/docs/cli
