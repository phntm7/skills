---
name: humanizer
description: >
  Edit human-facing text (Ukrainian or English) so it reads clear, concise and
  human: remove AI-writing tells and apply Strunk's core rules. Use when the
  user invokes it on a draft, doc, message or post.
disable-model-invocation: true
---

# Humanizer

Edit the text the user gives you (or names) so it reads like a careful human
wrote it: plain, specific, and no longer than it needs to be. Two sources
feed this: Wikipedia's field guide to AI-writing tells, and Strunk's *The
Elements of Style*.

## What a good edit does

- **Keeps meaning and facts.** Never invent specifics to replace vague
  claims. If a sentence says "experts believe" and no source is known, cut
  the attribution or flag it; don't make one up.
- **Keeps the author's voice and register.** A technical README stays
  neutral; a personal post can keep opinions, first person, and uneven
  rhythm. Don't flatten a voice into "clean" prose, and don't add
  personality the author didn't have.
- **Fixes the substance, not only the surface.** Tells such as puffery or
  vague attribution often hide a missing fact or a weak claim. Fix that
  (cut, make concrete, or flag it) rather than swapping synonyms.
- **Stays in the text's language.** Edit Ukrainian as Ukrainian; don't
  impose English punctuation or calque English fixes (see below).

## Main tells to remove

Full catalogue with before/after examples:
[references/ai-patterns.md](references/ai-patterns.md). The ones that
matter most:

- Inflated significance: "serves as a testament", "pivotal moment",
  "evolving landscape", "відіграє ключову роль", "є яскравим прикладом".
- Promotional adjectives: vibrant, seamless, robust, groundbreaking,
  nestled; «унікальний», «інноваційний», «неперевершений».
- Trailing "-ing" analysis: "..., highlighting/ensuring/reflecting X";
  Ukrainian «..., що підкреслює/свідчить про/забезпечує».
- AI vocabulary clusters: delve, foster, showcase, underscore, tapestry,
  intricate, crucial, additionally.
- Vague attribution: "experts argue", "observers note", «фахівці
  вважають».
- Negative parallelisms and "not X, not Y, just Z" lists; forced triples.
- Copula avoidance: "serves as / boasts / features" where "is / has" fits.
- Chatbot residue: "I hope this helps", "Great question!", "Certainly!",
  knowledge-cutoff hedges, "It's important to note", "In conclusion",
  generic upbeat endings.
- Formatting tics: bold on every term, "**Label:** sentence" bullet lists
  where prose reads better, emoji bullets, Title Case Headings (English).
- Filler and stacked hedges: "in order to", "due to the fact that", "could
  potentially possibly".

## Strunk's rules that do the most work

Summary and examples: [references/strunk.md](references/strunk.md).

- Omit needless words.
- Use the active voice when the actor matters.
- Put statements in positive form ("forgot", not "did not remember").
- Prefer definite, specific, concrete language.
- Keep related words together; put the emphatic word at the end.
- One paragraph per topic, opening with its point.
- Express parallel ideas in parallel form.

## Ukrainian specifics

- The dash (тире) is standard Ukrainian punctuation (between subject and
  predicate, before a generalisation, in dialogue). Don't strip it as an
  "em-dash tell"; remove only dashes used as English-style dramatic pauses.
- Keep «ялинки» quotes in Ukrainian text; don't convert to "straight"
  quotes.
- Common tells besides the calques above: канцелярит («здійснювати»,
  «з метою», «на сьогоднішній день», «у зв'язку з тим, що», «даний»,
  «являється»), «варто зазначити / важливо підкреслити», «не лише ..., а
  й ...» in every paragraph, «у сучасному світі» openings.
- Prefer verbs to verbal nouns: «перевірили», not «здійснили перевірку».

## Output

Return the edited text. Add a short list of the main changes only when the
edit is large or the user asked why; flag any claim you couldn't verify or
make concrete instead of silently keeping or inventing it. If the user
named a file, edit it in place.

## Credits

- Humanizer by @blader, <https://github.com/blader/humanizer> (MIT), based
  on [Wikipedia:Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing)
  by WikiProject AI Cleanup.
- writing-clearly-and-concisely by @joshuadavidthomas,
  [joshuadavidthomas/agent-skills](https://github.com/joshuadavidthomas/agent-skills)
  (MIT), adapted from [obra/the-elements-of-style](https://github.com/obra/the-elements-of-style).
- William Strunk Jr., *The Elements of Style* (1918, public domain).
- Merged and condensed 2026-12-15; Ukrainian notes added.
