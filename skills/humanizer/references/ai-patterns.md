# AI-writing patterns: catalogue

Condensed from [Wikipedia:Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing)
(WikiProject AI Cleanup, CC BY-SA 4.0) via blader/humanizer v2.1.1 (MIT).
Retrieved March 2026; condensed 2026-12-15.

Why these appear: LLMs regress to the mean. Specific, unusual facts get
replaced by generic, positive, important-sounding statements, so the subject
becomes "simultaneously less specific and more exaggerated".

These are signs, not rules. Humans write some of them too; perfect grammar,
formal letters, or "fancy" words alone prove nothing. Treat each sign as a
pointer to a weaker underlying problem (missing fact, padding, unsupported
claim) and fix that.

## Content

1. **Inflated significance and legacy.** *stands/serves as, testament,
   pivotal/crucial/key role, underscores its importance, reflects broader,
   marking a shift, evolving landscape, indelible mark, deeply rooted.*
   - Before: "established in 1989, marking a pivotal moment in the evolution
     of regional statistics in Spain."
   - After: "established in 1989 to collect and publish regional statistics."
2. **Notability name-dropping.** Lists of outlets or follower counts with no
   content. Replace with one specific, sourced fact ("In a 2024 NYT
   interview, she argued ...").
3. **Superficial "-ing" analysis.** *highlighting, underscoring, ensuring,
   reflecting, symbolizing, contributing to, fostering, showcasing* tacked
   on for fake depth. Cut it, or state the fact with its source.
4. **Promotional tone.** *boasts, vibrant, rich, profound, nestled, in the
   heart of, renowned, breathtaking, must-visit, stunning, seamless,
   cutting-edge.* Replace with what is actually there.
5. **Vague attribution.** *Experts argue, observers note, industry reports,
   several sources* (when one or none is cited). Name the source or cut it.
6. **Formulaic "challenges and future" sections.** "Despite its ..., X
   faces challenges ... Despite these challenges, X continues to thrive."
   Replace with concrete events and dates, or delete.
7. **Didactic disclaimers.** *It's important/crucial to note/remember;
   may vary.* Usually deletable; keep the fact, drop the lecture.
8. **Summaries and conclusions.** *In summary, In conclusion, Overall*, and
   paragraphs that restate their own opening. Cut unless the piece is long
   enough to need a summary.
9. **Generic positive endings.** "The future looks bright", "exciting times
   lie ahead". Replace with a concrete plan or end earlier.

## Language

10. **AI vocabulary.** *Additionally, align with, crucial, delve,
    emphasizing, enduring, enhance, fostering, garner, highlight (verb),
    interplay, intricate, key (adj.), landscape (abstract), leverage,
    multifaceted, pivotal, realm, showcase, tapestry, testament, underscore,
    valuable, vibrant.* They cluster; one alone is weak evidence.
11. **Copula avoidance.** *serves as, stands as, represents, boasts,
    features, offers* where *is/has* fits.
    - Before: "Gallery 825 serves as LAAA's exhibition space ... and boasts
      over 3,000 square feet."
    - After: "Gallery 825 is LAAA's exhibition space ... It has 3,000
      square feet."
12. **Negative parallelism.** "It's not just X, it's Y"; "not merely ...
    but ...". State the point directly.
13. **Outlines of negatives.** "No X. No Y. Just Z." / "Not A, not B, not
    C: just D." Rhetorical padding; say what is there.
14. **Rule of three.** Ideas forced into triples ("innovation, inspiration,
    and insights"). Use the natural number of items.
15. **Synonym cycling.** protagonist → main character → central figure →
    hero. Repeat the clearest word.
16. **False ranges.** "from the Big Bang to dark matter" where the ends are
    not on one scale. List the topics.
17. **Filler phrases.** in order to → to; due to the fact that → because;
    at this point in time → now; has the ability to → can; it is important
    to note that X → X.
18. **Stacked hedging.** "could potentially possibly be argued that ...
    might" → "may".

## Style and formatting

19. **Em-dash overuse** in English, used as punchy pauses. Use commas,
    colons, parentheses or a full stop. (Ukrainian тире is normal
    punctuation; see SKILL.md.)
20. **Boldface everywhere.** Bold only what a skimmer must not miss.
21. **Inline-header lists.** "- **Performance:** Performance has been
    improved ..." Turn into prose, or keep the list without repeating the
    label in the sentence.
22. **Title Case Headings** in English. Use sentence case unless the
    house style says otherwise.
23. **Emoji bullets and headings.** Remove.
24. **Curly quotes in plain-text/code contexts.** Use straight quotes where
    the medium expects them (code, Markdown source, English plain text).
25. **Markdown in a non-Markdown medium** (asterisks in an email, `##` in
    a chat message that won't render).

## Communication residue

26. **Chatbot correspondence.** *I hope this helps, Of course!, Certainly!,
    Would you like me to ..., Let me know if ..., Here is an overview of
    ...*. Delete.
27. **Knowledge-cutoff hedges.** *As of my last update; while specific
    details are limited in available sources.* Find the fact or cut the
    sentence.
28. **Sycophancy.** *Great question! You're absolutely right!* Respond to
    the substance.
29. **Subject lines and letter scaffolding** pasted into a message body
    ("Subject: Request for review ...").
30. **Placeholders and template text** left unfilled: `[Your Name]`,
    `INSERT_URL`, `2025-XX-XX`.
31. **Tool and citation artefacts.** `citeturn0search1`, `oaicite`,
    `contentReference[...]`, `utm_source=chatgpt.com`, references that
    don't exist or don't support the claim. Remove and verify sources.

## Full example

Before:
> The new software update serves as a testament to the company's commitment
> to innovation. Moreover, it provides a seamless, intuitive, and powerful
> user experience—ensuring that users can accomplish their goals
> efficiently. It's not just an update, it's a revolution in how we think
> about productivity. Industry experts believe this will have a lasting
> impact on the entire sector, highlighting the company's pivotal role in
> the evolving technological landscape.

After:
> The software update adds batch processing, keyboard shortcuts, and
> offline mode. Early feedback from beta testers has been positive, with
> most reporting faster task completion.

What changed: cut inflated significance, "Moreover", the promotional
triple, the em-dash + "ensuring" clause, the negative parallelism, the
vague "experts believe", and "pivotal role / evolving landscape"; replaced
them with the concrete features and feedback (taken from the source
material, not invented).
