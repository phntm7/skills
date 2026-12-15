# Skill Evaluation

Last verified: 2026-12-15

Load this for a skill that will be reused often, published, or used where
mistakes are costly. For a small personal skill, one should-trigger prompt and
one near miss are enough.

## Trigger checks

Start from [../assets/trigger-eval-template.yaml](../assets/trigger-eval-template.yaml).

- Should trigger: direct requests, indirect or casual phrasing, the tool,
  platform or file names that matter, adjacent tasks this skill should still
  win.
- Should not trigger: shared keywords with different intent, domains owned by
  another skill, simple tasks the base agent handles alone.

Keep suites small: 2–5 positives, 2–3 near misses, 1–3 edge cases that failed
before.

## Behavior checks

- Compare output with and without the skill, and old vs. new versions, on the
  same tasks. Track score and cost (tokens, time, tool calls) — a change that
  adds cost without raising the score is a regression.
- Grade against concrete expectations: required fields or sections, files
  touched, required or forbidden commands, a runnable validator.
- Ask the user to judge qualitative output before optimizing for it.

## Semantic review

Read the composed skill (SKILL.md plus everything it links) as instructions an
LLM will follow:

- contradictions between files, sections or the description;
- ambiguous nouns ("the file", "the output") and missing precedence;
- missing paths for absent tools, failed commands, partial success;
- boosters, per-step rituals, mandatory delegation, reasoning scaffolds,
  hardcoded model names, generic advice;
- references not linked from `SKILL.md`, or linked without the case that
  should load them;
- host-specific assumptions in the portable path.

Fix the section that causes a problem rather than rewriting the skill. When
files conflict, fix the most durable source first (`SKILL.md`, then the repo's
`AGENTS.md`).

## Avoid overfitting

- Add a rule only if it generalizes beyond the eval that exposed it, and give
  its reason.
- Repeated helper code → `scripts/`; repeatedly searched facts → `references/`.
- A noisy check means fixing the check, not adding defensive prose.

## Sources

- Anthropic skill creator: https://github.com/anthropics/skills/tree/main/skills/skill-creator
- OpenAI skill creator: https://github.com/openai/skills/tree/main/skills/.system/skill-creator
- Agent Skills reference validator: https://github.com/agentskills/agentskills/tree/main/skills-ref
