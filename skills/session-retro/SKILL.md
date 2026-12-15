---
name: session-retro
description: >
  Retro on the friction the agent hit in the current session (tools, docs,
  codebase, environment, task wording, own missteps) with prioritized fixes,
  proposed but not applied.
disable-model-invocation: true
---

# Session Retro

Look back over this session and report the friction that actually happened,
with fixes that would make the next session in this repo smoother. Read-only:
propose edits, apply them only after the user approves.

## What counts

Anything that cost retries, tokens, time, or a wrong turn: a failed or
flaky command, a missing or non-obvious flag, stale or contradictory
instructions, a misleading name or file location, an environment surprise,
a request that was easy to misread, a misstep of your own that a doc or
guardrail would have prevented. Small items are welcome: a doc line that
needed a second read is exactly what this retro is for.

Report only what you observed in this session. If nothing caused friction
in an area, leave it out; don't list empty categories. If the session was
smooth, say so in one line.

## Each finding

- **What happened**: the event, grounded in the transcript or tool output
  (command, error, file).
- **Cause**: why it happened, without blame; your own missteps included.
- **Cost**: what it took (retries, detours, time).
- **Fix**: a concrete change: file and wording to edit, rule for
  `AGENTS.md`/`CLAUDE.md`, script to add, rename. If there is no
  actionable fix, put it under final thoughts instead.

## Report

1. Findings, most costly first.
2. Final thoughts: observations without a direct fix (optional).
3. Recommended next changes: 1–5 fixes ranked by leverage, phrased so the
   user can approve each one. If a recurring workflow surfaced, name it here
   as a candidate skill, script, or instruction rule.
