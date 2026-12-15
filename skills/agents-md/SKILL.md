---
name: agents-md
description: >
  Create, update, audit or sync agent instruction files (AGENTS.md, CLAUDE.md,
  GEMINI.md) for Claude Code, Codex, OpenCode and Antigravity. Use when asked to
  init, add a rule to, clean up, audit or reconcile AGENTS.md or CLAUDE.md.
---

# AGENTS.md

Instruction files load into every session of every agent, so each line costs
context on every task and steers behavior whether or not it still fits. The
goal is a short, current file that holds only what an agent cannot infer from
the repo, stated once, with its reason.

Last verified: 2026-12-15 (Claude Code 2.1.346, Codex 0.177.4, agy 1.5.27).

## Which file loads where

`AGENTS.md` is the canonical shared file. Per-client details, settings keys
and size caps: [references/clients.md](references/clients.md) — read it when
debugging what loaded or setting up a non-default layout.

- **Claude Code** (2.1.277+) reads `AGENTS.md` natively. In the default mode it
  does so only when no `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md`
  exists in the working directory or above; with
  `claude-md-and-agents-md` it reads both and skips an `AGENTS.md` that a
  `CLAUDE.md` already imports or symlinks. A `CLAUDE.md` of `@AGENTS.md` plus
  Claude-only notes therefore works in every mode that loads project
  instructions (`managed-only` loads none).
- **Codex** walks root → cwd, one file per directory (`AGENTS.override.md`,
  then `AGENTS.md`); combined cap 32 KiB by default.
- **OpenCode** reads `AGENTS.md` (falls back to `CLAUDE.md` per directory).
- **Antigravity** reads `GEMINI.md` and `AGENTS.md` walking up from cwd to the
  repo root, plus `.agents/rules/*.md`; global customizations live in
  `~/.gemini/config/`. Each rule file is capped at 24 KB.
- Rules that must run at a fixed lifecycle point (before a tool call, at
  session end) belong in hooks, not prose. Task-specific procedures belong in
  skills. Claude-only path-scoped rules go in `.claude/rules/` with `paths`.

## Create

Read the repo first: manifests, task runners, CI, README, existing instruction
files in the repo and its ancestors. Then write `AGENTS.md` with what is
expensive to look up or impossible to infer:

- the focused test/lint/build commands and when each is required;
- required env, generated code, migration and release rules;
- unwritten conventions, the reason behind unusual choices, known gotchas;
- autonomy boundaries, once: what needs confirmation and which routine steps
  do not;
- done criteria for common work ("every touched package's tests pass").

Point at `package.json`, `Makefile` or `--help` for the rest instead of
copying them. Aim well under 200 lines. Add a `CLAUDE.md` (`@AGENTS.md`
first, then a `## Claude Code` section) only for Claude-specific notes or when
native reading does not apply (a `CLAUDE.local.md`, mode `claude-md`, old
versions). Merge, don't overwrite, any non-empty file already there.

## Update and sync

- Fit a new rule into the existing structure; check commands and paths against
  the repo before keeping or adding them.
- Personal or machine-specific notes go in user-level files
  (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`) or a gitignored
  `CLAUDE.local.md`, not the shared repo file.
- When `AGENTS.md` and `CLAUDE.md` diverge, merge universal content into
  `AGENTS.md` and shrink `CLAUDE.md` to the import plus Claude-only notes.
  Keep an existing wrapper unless the user wants it gone.
- Change only what the request or accuracy needs; preserve working structure.

## Audit checklist

Report each hit as `file:line — problem → fix`, most harmful first, before
editing unless the user asked you to fix directly.

- **Boosters**: ALWAYS/NEVER/MUST/CRITICAL/IMPORTANT in caps, "be extra
  careful". They raise cost without raising quality; use plain wording and
  the effort setting. Keep firm wording only for real invariants (secrets,
  destructive or paid actions) with the reason. Models read "never" as
  absolute, so write the exception ("ask before deleting files").
- **Per-step verification rituals**: "double-check after every action",
  reviewer after each step. Replace with one check against done criteria.
- **Mandatory delegation or fixed roles**: "always spawn a reviewer", org-chart
  agents. Say when delegation pays (parallel independent work, isolated or
  large context) and let the agent decide.
- **Reasoning scaffolds**: "think step by step", `<thinking>` tags, "explain
  your reasoning in the answer". Current models think natively; asking Claude
  to write out its reasoning can trigger refusals. Ask for conclusions and
  evidence.
- **Fixed procedures** where goal + reason + done criteria would do. Keep
  ordered steps only when order or completeness matters.
- **Rules without reason or scope**: add when it applies and why, or delete.
- **Stale facts**: model names and versions, dates, expired permissions or
  promos, removed commands and paths. Verify or delete; point model choice at
  one policy file instead of listing models.
- **Duplicated facts** that belong in one source: keep one, replace the rest
  with a pointer that says when to read it.
- **Piled-up caution**: approval rules and "stop at first error" lines that
  stall routine work; list the steps that need no approval instead.
- **No-ops and generic advice**: lines the agent already follows, README
  copies, coding platitudes.
- **Hidden resource signals**: vague "be economical" instead of real limits
  (quotas, timeouts, token budgets the agent cannot see).
- **Missing harness-issue channel** for unattended runs: add a line such as
  "End unattended runs with a `Harness issues` list (missing files or tools,
  broken credentials, silent tool failures) or `none`."
- **Secrets or vulnerability details** in a repo-shipped file.
- **Conflicts** with host system prompts, sandbox or approval policy, or
  between sections and files.

## Done when

- Every retained line is project-specific, current and stated once.
- Documented commands were run or are reported as not run.
- Imports and symlinks resolve; in Claude Code's default mode no ancestor
  `CLAUDE.md` or `CLAUDE.local.md` silently hides `AGENTS.md`.
- The diff contains only intended changes.

Report: files changed, canonical layout (`AGENTS.md` only / `CLAUDE.md`
imports / separate), what was added or removed and why, checks not run.
