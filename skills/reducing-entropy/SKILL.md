---
name: reducing-entropy
description: >
  Manual-only: bias a design, refactor, or feature toward the smallest total
  codebase and look for what can be deleted. Use only when the user asks for
  it by name or asks to minimize code.
disable-model-invocation: true
---

# Reducing Entropy

More code begets more code. This skill biases the work toward the smallest
codebase that still does the job.

Core question: what does the codebase look like *after*?

## The goal

Less total code in the final codebase, not less code to write right now.

- Writing 50 lines that delete 200 is a win.
- Keeping 14 functions to avoid writing 2 is a loss.
- "No churn" is not a goal. Measure the end state, not the effort.

## Questions to ask

1. **What is the smallest codebase that solves this?** Not the smallest
   change: the smallest result. Could 14 functions be 2? Could the feature be
   deleted?
2. **Does the change shrink or grow the total?** Compare lines, files and
   concepts before and after. Growth is sometimes right, but it needs a
   reason the user would accept, not "it's cleaner".
3. **What can be deleted?** What does this make obsolete? What existed only
   to support what is being replaced?

## Red flags

- "Keep what exists": status-quo bias; the question is total code, not churn.
- "This adds flexibility": for what? YAGNI.
- "Better separation of concerns": more files and functions are more code;
  separation isn't free.
- "Type safety": worth how many lines? Sometimes a runtime check in less
  code wins.
- "Easier to understand": 14 things are not easier than 2.

## When this doesn't apply

- The code is already minimal for what it does.
- A framework with strong conventions (don't fight it).
- Regulatory or compliance requirements mandate the structure.
- Retrofitting later would cost far more than adding now (see
  `expensive-to-add-later.md` below).

## Optional reading

Mindsets in `references/`, useful when a design choice is contested:

- [simplicity-vs-easy.md](references/simplicity-vs-easy.md): simple
  (not intertwined) vs easy (familiar).
- [design-is-taking-apart.md](references/design-is-taking-apart.md):
  separate and compose rather than add.
- [data-over-abstractions.md](references/data-over-abstractions.md):
  generic data structures over custom types.
- [expensive-to-add-later.md](references/expensive-to-add-later.md): PAGNI,
  the exceptions to YAGNI.

In the report, state the before/after size (lines, files) and what was
deleted.

## Attribution

Original skill by @joshuadavidthomas,
[joshuadavidthomas/agent-skills](https://github.com/joshuadavidthomas/agent-skills)
(MIT). Adapted 2026-12-15: removed the mandatory mindset-loading ritual and
the hard net-line-count rejection.
