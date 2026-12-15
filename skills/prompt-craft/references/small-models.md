# Cheap and Fast Tiers

Checked: 2026-12-15. Use when briefing a cheap or fast model for narrow work
(GPT-6 Luna, DeepSeek V4.1 Flash, GLM Flash, MiMo, Haiku, local models). The
lean-prompt advice in `SKILL.md` targets frontier models; these tiers still
need more spelled out.

- One bounded job per prompt. Name the exact files, inputs and output.
- Make implicit steps and decision rules explicit, including edge cases.
- Prefer closed outputs: enums, fixed JSON, templates. One correct example,
  plus a counterexample when needed.
- Keep context small and relevant; drop old history and tool output.
- Simple concrete checks help; open-ended self-critique wastes tokens.
- Check effort floors in `~/.agents/model-policy.md` (some tiers collapse below
  `max`).
- Escalate to a stronger model for unstated architecture or intent,
  conflicting instructions, many-file planning, side-effecting tools, evidence
  synthesis, or security judgment. Review the result as the model policy or
  project rules require.
