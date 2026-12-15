---
name: skill-create
description: >
  Create or improve a portable Agent Skill (SKILL.md, trigger description,
  references, scripts, agents/openai.yaml) for Claude Code, Codex, OpenCode
  and Antigravity. Use when asked to make, restructure, trim or validate a
  skill.
---

# Skill Create

A skill earns its place by giving the agent facts it cannot infer — exact
commands, version quirks, auth and cost boundaries, gotchas — at the moment it
needs them. Its description loads on every turn, its body on every use, so
both stay short. Build for the shared `SKILL.md` contract first; add platform
metadata only when that platform's behavior is needed.

Last verified: 2026-12-15 (skills 1.10.1).

## References

- Frontmatter, naming, resource layout, progressive disclosure:
  [references/portable-skill-format.md](references/portable-skill-format.md)
- Install paths and platform fields for Codex, Claude Code, OpenCode,
  Antigravity and the `skills` CLI:
  [references/platform-notes.md](references/platform-notes.md)
- Trigger evals and iteration for reused or high-stakes skills:
  [references/evaluation.md](references/evaluation.md)
- Optional: the `prompt-craft` skill when the body is prompt-heavy (agent
  briefs, model-specific settings).

## Before writing

- **Is it worth a skill?** Skip or shrink it if it restates generic best
  practice the model already follows ("clean code", "React best practices",
  "write good commits") — that spends context and narrows judgment. Keep only
  the project- or tool-specific part.
- **Overlap:** search existing skills; update one instead of adding a
  near-duplicate. Split only when the new part has its own trigger word or
  another skill must reach it.
- **Invocation:** model-invoked when the agent should reach it on its own (a
  tool or task type the user names); its description is permanent context.
  User-invoked when it only makes sense on explicit request: Claude Code
  `disable-model-invocation: true` plus Codex
  `policy.allow_implicit_invocation: false` in `agents/openai.yaml`, with a
  one-line human-facing description. Two user-invoked skills cannot reach each
  other, so shared reference goes in a model-invoked skill or a plain file.

## Writing

- Open with what the skill is for and when it applies, then the facts the
  model can't infer. Cut generic advice.
- Goal, reason and done criteria instead of numbered rituals; ordered steps
  only where order matters.
- No boosters (ALWAYS/NEVER/MUST/CRITICAL in caps, "be extra careful"). Firm
  wording only for real invariants — secrets, destructive or paid actions —
  with the reason.
- No per-step verification rituals; one check against completion criteria.
  No mandatory delegation or fixed subagent roles. No hardcoded model rosters
  (point to `~/.agents/model-policy.md`).
- Inline what every branch needs; move what only some branches reach into
  `references/`, linked from `SKILL.md` with the case that should load it.
  Repeated or fragile code goes in `scripts/`, templates in `assets/`.
- `SKILL.md` well under 150 lines. Add `Last verified: <date> (<tool>
  <version>)` when you checked a CLI; check with `--version` / `--help`.
- Description: one sentence of capability plus concrete triggers, front-loaded
  keywords, under ~400 characters; one trigger per branch the body handles.

## Create and validate

In this repo, skills live in `skills/<name>/`; don't add copies under
`.agents/skills`, `.claude/skills` or `.opencode/skills` except to test an
install.

```bash
# scaffold (includes agents/openai.yaml; --no-codex-metadata to skip)
python3 -I skills/skill-create/scripts/init_skill.py <name> --path skills --resources references
# or the bare CLI scaffold: skills init <name>

python3 -I skills/skill-create/scripts/validate_skill.py skills/<name>
DISABLE_TELEMETRY=1 skills add . --list     # discovery check
```

Keep `agents/openai.yaml` in sync: display name, short description,
`default_prompt` naming `$<skill-name>`.

## Done when

- The validator passes and `skills add . --list` shows the skill.
- Every linked file exists; scripts you ship have been run once.
- One realistic should-trigger prompt and one near miss were checked against
  the description.
- Nothing in the body is generic advice, a booster, a ritual or a stale
  model name.

## Sources

- https://agentskills.io/specification
- https://developers.openai.com/codex/skills/
- https://code.claude.com/docs/en/skills
- https://opencode.ai/docs/skills/
- `~/.gemini/antigravity/builtin/skills/agy-customizations/docs/skills.md`
- https://www.skills.sh/docs/cli
