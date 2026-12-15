# Gemini 4 Prompting Notes

Checked: 2026-12-15. Use for `gemini-4-carbon`, `gemini-4-neon`,
`gemini-4-hydrogen` (Antigravity or the Gemini API). `gemini-4-argon` is
deprecated and routes to Carbon after 2026-12-15.

## Models and controls

- **Carbon:** strongest reasoning. `thinking_level` low / medium / high,
  default medium.
- **Neon:** frontier intelligence with fast task completion. low / medium /
  high / xhigh, default high.
- **Hydrogen:** fast, efficient everyday coding and agentic work. Same levels
  as Neon, default high.
- `minimal` is not supported on Gemini 4. All three: 1M context.
- Custom `temperature`, `top_p`, `top_k` are ignored with a deprecation
  warning and will become 400 errors; remove them.
- Stateless tool loops must resend thought blocks and built-in tool signatures
  exactly as received; stateful mode (`store: true` +
  `previous_interaction_id`) handles that for you.

## Prompting

Google's prompting page still labels its core section "Gemini 3"; these points
are stated for the Gemini 3 and 4 series together:

- Thinking is internal; don't ask for reasoning steps in the output. For heavy
  problems, raise `thinking_level` rather than adding "think hard".
- Be direct; use one delimiter style (XML tags or Markdown headings); define
  ambiguous terms.
- Default style is concise; ask explicitly for detailed or conversational
  output.
- Put critical constraints, persona and output format in the system
  instruction or at the start; for long context, material first, then the
  question.
- Keep personas from conflicting with task rules; Gemini can over-weight them.
- When the context is the only source of truth, say so.

## Sources

- [Gemini models](https://aistudio.google.com/docs/models)
- [Thinking](https://aistudio.google.com/docs/thinking)
- [Prompting strategies](https://aistudio.google.com/docs/prompting-strategies)
