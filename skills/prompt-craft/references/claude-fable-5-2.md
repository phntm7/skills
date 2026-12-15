# Claude Fable 5.2 Prompting Notes

Checked: 2026-12-15. Use for `claude-fable-5-2` (and Claude Mythos 5.2). For
Opus, read [claude-opus-5-5.md](claude-opus-5-5.md).

## Effort

- Default `high` on the API. `low` for well-specified or high-volume work
  (scores near Fable 5.1 at higher effort), `medium` for interactive coding
  and chat, `xhigh`/`max` only where measured. Rerun the effort sweep; levels
  tuned on Fable 5.1 or Opus 5.5 don't carry over.
- At `medium`+ it thinks before almost every reply; "answer directly without
  deliberating" no longer stops that. Lower effort instead.
- Effort barely changes reply length; prompt for length and tone.
- Per-message effort keeps the cache when switching levels mid-conversation
  (beta `mid-conversation-output-config-2026-07-01`).

## Behavior to steer

- **Early stops** (listing what's left, offering to continue), mostly at
  `low`/`medium`: tell it to keep going through ordinary obstacles (errors,
  timeouts, empty results) and stop only for deliberate blockers or needed
  input. Keep your own confirmation for risky actions.
- **Code ownership:** it adds to existing structure unless told the code is
  its own; "You are the owner and long-term maintainer of this codebase"
  makes it consolidate and fix more, at ~70–80 % more output tokens. Leave the
  sentence out when the user wants minimal change.
- **Silent long turns:** progress updates arrive as `thinking` blocks, empty at
  the default `display: "omitted"`; set `display: "updates"` (beta
  `thinking-display-updates-2026-08-18`) and render them before prompting for
  more narration.
- **Subagents:** delegates readily when the harness invites it and uses
  reviewer subagents at `xhigh`/`max`. Remove standing "delegate" lines; state
  the cost of a subagent in the tool description if it over-delegates.
- **Piled-up caution:** follows old cautious notes closely. Delete cautions
  whose reason expired, name the steps that need no approval, rewrite "never X"
  as "ask before X" where you mean that.
- **Style rules** are followed literally; hard limits like "≤ 20 words per
  sentence" make prose choppy.

## Harness

- Preserved thinking: changing `system`, `tools` or an earlier message fails the
  prefix check (400). Keep history append-only; put new instructions in the
  newest turn; use compaction or context editing to shorten.
- A token budget written into the prompt changes how much it spends; test
  without it.
- Requests to write reasoning into the answer hit the `reasoning_extraction`
  refusal; read `display: "summarized"` thinking instead.

## Sources

- [Prompting Claude Fable 5.2](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2)
- [What's new in Claude Fable 5.2](https://platform.claude.com/docs/en/models/fable-5-2/whats-new-fable-5-2)
