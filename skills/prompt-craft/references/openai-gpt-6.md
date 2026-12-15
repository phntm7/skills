# OpenAI GPT-6 Prompting Notes

Checked: 2026-12-15.

## Models and controls

- `gpt-6.3-astra`: flagship for the hardest reasoning, coding and design.
- `gpt-6.2-sol`: balanced everyday coding and agents at scale.
- `gpt-6.1-terra`: fast visual reasoning, computer use and writing.
- `gpt-6-luna`: most efficient, focused high-volume work.
- Reasoning effort: Astra and Sol accept low / medium / high / xhigh / max (no
  `none`); Terra and Luna also accept `none`.
- Use the Responses or Agents API. Moving from 6.2 Astra to 6.3: drop
  `reasoning.mode: "pro"` and change `service_tier: "ultrafast"` to `"fast"`
  (in the Agents API, in the same request as the model change).

## Prompting the current family

The latest-model guide is measured on Astra; check Sol, Terra and Luna before
generalizing.

- Start from the existing prompt and remove broad formatting, style or design
  rules one at a time; keep the conventions your app relies on.
- Unsupervised work: define how to verify results, allow other approaches,
  have it check with the user before substituting a different result, finish
  the unblocked part and explain what's incomplete.
- When challenged, it should weigh feedback on its merits, defend sound work
  and correct specific mistakes.
- Progress updates: say how often and what to report; skip when nothing
  changed.
- Writing for others: give audience and purpose; leave out internal
  deliberation.
- Skills and repo prompts: short trigger descriptions, root skills as routers,
  outcomes over recipes, docs linked by the situation that needs them, no
  capitalized pressure or generic test encouragement. Guidance that helps Luna
  can over-constrain Astra.

## Sources

- [OpenAI models](https://developers.openai.com/api/docs/models)
- [OpenAI latest-model guide](https://developers.openai.com/api/docs/guides/latest-model)
- [Rethinking skills and prompts for GPT-6 Astra](https://developers.openai.com/blog/rethinking-skills-and-prompts-for-gpt-6-astra)
