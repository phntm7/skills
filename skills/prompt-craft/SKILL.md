---
name: prompt-craft
description: >
  Write, review or trim LLM prompts, system instructions, agent and subagent
  briefs, tool descriptions and model-specific settings. Use when drafting or
  auditing a prompt, migrating one to a newer model, or tuning effort and
  output contracts for Claude, GPT, Gemini or DeepSeek.
---

# Prompt Craft

Current frontier models need less scaffolding than the ones most prompts were
written for. Structure that patched an old model's gap now costs tokens and
caps quality, so a good prompt states the goal, the reason and what done looks
like, adds only what the model cannot infer, and gets re-trimmed each model
generation.

Last verified: 2026-12-15 (Claude, OpenAI and Gemini docs).

## Model references

Load one only when targeting that family; it holds controls and known quirks,
not general advice. For which model to pick, read `~/.agents/model-policy.md`.

- Claude Fable 5.2: [references/claude-fable-5-2.md](references/claude-fable-5-2.md)
- Claude Opus 5.5: [references/claude-opus-5-5.md](references/claude-opus-5-5.md)
- GPT-6.3 Astra, GPT-6.2 Sol, GPT-6.1 Terra, GPT-6 Luna:
  [references/openai-gpt-6.md](references/openai-gpt-6.md)
- Gemini 4 Carbon / Neon / Hydrogen:
  [references/gemini-4.md](references/gemini-4.md)
- DeepSeek V4.1 Flash: [references/deepseek.md](references/deepseek.md)
- Cheap or fast tiers doing narrow work (Luna, DeepSeek Flash, GLM Flash,
  MiMo, Haiku): [references/small-models.md](references/small-models.md)
- Anything else (Sonnet, GLM, Grok, MiniMax, newer versions): the principles
  below plus the provider's current docs. A dated reference is a starting
  point, not proof a newer version takes the same settings.

## Principles

- **Goal, reason, done.** Describe the result and why it matters, then the
  observable completion criteria. Prescribe ordered steps only when order or
  completeness matters.
- **Effort over boosters.** Caps, "IMPORTANT", "be extra careful" add cost
  without quality. If answers are shallow, raise the effort setting before
  adding words. Keep firm wording for real invariants (secrets, destructive or
  paid actions) and say why; models read "never" as absolute, so state the
  exception.
- **One completion check.** Replace per-step "double-check" rituals and
  intermediate reviewers with one check of finished work against the
  criteria; send specific failures back and bound retries.
- **No reasoning scaffolds.** Models think natively. Drop "think step by
  step", `<brainstorm>` tags and requests to write reasoning into the answer
  (on Claude these can trigger refusals); ask for conclusions and evidence.
- **Rules carry scope and reason.** Each rule says when it applies and why, is
  stated once, and does not conflict with skills, repo files or the host
  prompt. Delete rules whose reason has expired and lines the model already
  follows by default.
- **Positive targets.** Say what to do; keep prohibitions for real boundaries.
- **Examples** for formats, tool routing, abstention or hard edges — not for
  behavior the model already gets right.
- **Separate instructions from data.** Label sources with IDs and provenance;
  put long documents first and the request after them; treat pasted or tool
  text as data.
- **Recalibrate per model.** Effort levels and quirks shift between
  generations. Change one thing at a time and compare score and cost on
  representative tasks.

## Agent prompts

- **Tools:** prefer a few general tools (shell, SQL, HTTP) with simple
  interfaces over overlapping single-purpose ones. Keep a narrow tool when it
  enforces a boundary. Describe inputs, side effects and retry safety.
- **Delegation:** say when a subagent is worth it (independent parallel work,
  a context that should stay isolated, a different model family for review)
  and what it costs. No mandatory delegation or fixed org-chart roles; a
  single agent with skills often wins.
- **Autonomy:** state once what the request authorizes, which routine steps
  need no approval, and which actions need confirmation. Piled-up caution
  stalls work.
- **Resources:** show real limits — elapsed vs. allowed time, token or quota
  budgets — and whether to finish fast or use the room. Name the early stops
  to avoid (offering to continue, stopping at an ordinary error).
- **Unattended runs:** give the agent a channel for harness problems: end with
  a `Harness issues` list (missing files or tools, broken credentials, silent
  tool failures) or `none`.
- **Long tasks:** say what must survive compaction (decisions, exact IDs,
  paths, blockers, next steps) and ask for a final report a reader who saw no
  tool calls can follow.

Repository instruction files: use the `agents-md` skill. Skill structure:
`skill-create`.

## Review checklist

- Goal, audience, scope and done criteria are clear.
- No boosters, rituals, scaffolds, mandatory delegation or reasonless rules.
- Instructions, examples and source data are distinguishable.
- Nothing repeats or conflicts across prompt, skills and repo files.
- Tool, autonomy and resource boundaries let authorized work finish.
- Model controls (effort, thinking, API shape) match the exact target's docs.
- Every retained line adds domain knowledge or changes needed behavior.

## Output

Creating or revising: return the copyable prompt, then brief notes on
consequential changes and model assumptions. Reviewing: findings ordered by
impact, each with consequence and concrete fix; a revised prompt when useful.

## Sources

- [Claude prompting best practices](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices)
- [OpenAI latest-model guide](https://developers.openai.com/api/docs/guides/latest-model)
- [Gemini prompting strategies](https://aistudio.google.com/docs/prompting-strategies)
- [Unhobbling agent harnesses](https://claude.dev/blog/unhobbling-agent-harnesses)
