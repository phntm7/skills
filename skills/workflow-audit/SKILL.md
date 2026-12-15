---
name: workflow-audit
description: >
  Audit recent coding-agent session history (Claude Code, Codex, OpenCode,
  Antigravity) for repeated manual work and shortlist what to package as a
  skill, command, subagent, automation, or instruction update.
disable-model-invocation: true
---

# Workflow Audit

Find workflows the user repeats across agent sessions and recommend the
smallest reusable asset for each. The goal is leverage, not bulk: skip
one-offs and anything already covered.

## Scope

- **Agents**: the ones the user names; otherwise every one of Claude Code,
  Codex, OpenCode and Antigravity that has local history.
- **Time**: the user's range; otherwise the last 30 days.
- **Project vs global**: project scope (current repo) unless the user asks
  for all history.

State the scope you used at the top of the report. Paths, storage formats
and read commands per agent: [references/agent-locations.md](references/agent-locations.md).

## Project matching

Find the project root (cwd, Git root, remote origin slug, package/workspace
name). A session belongs to the project when:

- its recorded `cwd` / workspace is inside the project root; or
- it ran in a worktree whose common repo or origin matches; or
- it ran in a temp/worktree path containing the repo slug (for example
  `~/.t3/worktrees/<slug>-...`) **and** another signal confirms it
  (branch, file paths, session title).

Outside the project root, require two signals unless Git metadata proves
the same repo. Drop same-name projects when origin or package evidence
conflicts. Codex, OpenCode and Antigravity store history globally, so
filter by their `cwd` / directory / workspace fields.

## Evidence

Count workflows per session or task, never by keyword frequency inside one
transcript.

Read, in this order: user prompts, session titles and metadata, compaction
and final summaries, tool-call intent (commands, files touched). Fall back
to a bounded window of messages only around a candidate signal, to confirm
it. Never load whole transcripts.

Ignore injected `AGENTS.md`/`CLAUDE.md` text, skill listings, pasted docs
and prompts, raw tool output and logs, and quoted earlier summaries; they
repeat in every session and inflate counts.

## Confidence

- **High**: 3+ sessions on 2+ dates, or the same workflow in 2+ agents, or
  memory notes plus session evidence of a stable routine.
- **Medium**: 2 sessions, or 1 large costly workflow clearly likely to
  recur.
- **Low**: 1 occurrence, weak project match, or inferred from noisy text.
  List only if the user asked for everything.

A candidate is worth packaging when it recurs (or clearly will and is
costly), has stable inputs and a clear end state, would materially save
time or improve quality, and is not already covered.

## Existing coverage

For each candidate only, check whether something already covers it:
project and global `AGENTS.md`/`CLAUDE.md`, project `.claude/`, `.agents/`,
`.codex/`, `.opencode/` skills/commands/agents, global `~/.agents/skills/`,
`~/.claude/skills/`, `~/.claude/commands/`, `~/.claude/agents/`,
`~/.codex/`, `~/.config/opencode/`, `~/.gemini/config/skills/`.
Search by the candidate's keywords (`rg -il <term> <dirs>`); don't
inventory everything. If coverage exists but was ignored or is weak, the
recommendation is "extend X", not a new asset.

## Packaging choice

Pick the smallest form that works: instruction/memory update (a convention
or pitfall), extend an existing asset, skill (repeatable procedure with
non-obvious facts), command (user-triggered, stable arguments), subagent
(bounded task whose context should stay out of the main thread),
automation (scheduled check or report), or skip. Prefer portable skills
over agent-specific formats.

## Privacy

Session and memory files are sensitive plaintext. Never quote secrets,
tokens, cookies, credentials, private URLs, personal or customer data, or
unrelated message content; don't paste large transcript excerpts.
Describe evidence abstractly ("three sessions cleaned up release notes for
this repo").

## Side effects

Read-only by default. Create or edit assets only after the user approves
specific items (or asked up front to create them). Writes to global
locations (`~/.claude/`, `~/.codex/`, `~/.agents/`, `~/.config/opencode/`,
`~/.gemini/`) and anything scheduled or external (cron, LaunchAgents, CI
workflows) need explicit approval because they affect every project. When
packaging, use `skill-create`, `agents-md`, and `prompt-craft`.

## Output

One line of scope: agents scanned, date range, project/global, and any
source you could not read (missing store, binary format, locked DB).

Then the shortlist, strongest first:

```markdown
- **Workflow**: <short label>
  - Agents: <claude-code|codex|opencode|antigravity>
  - Evidence: <sessions, dates, abstract summary>
  - Confidence: <high|medium|low>
  - Existing coverage: <none | path>
  - Recommended form: <skill|command|subagent|automation|instruction update|extend X|skip>
  - Rationale: <why it is or isn't worth packaging>
```

End with the 1–3 items you would do first, phrased for approval.
