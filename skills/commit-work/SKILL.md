---
name: commit-work
description: >
  Create git commits from the requested work: stage only the intended changes,
  split unrelated changes into logical commits, and write messages in the repo's
  convention (Conventional Commits by default). Use when asked to commit, stage,
  split work into commits, or write a commit message.
---

# Commit Work

Goal: commits that contain only the work the user asked to commit, each one
logically scoped, with a message that says what changed and why. Stop once
the requested commits exist; leftover changes in the working tree are not
yours to commit unless the user said "commit everything".

## Scope

- Commit what the request covers: the files or change you were asked about,
  or the work you did in this session. Other dirty files may belong to the
  user or to parallel agents; leave them unstaged and mention them.
- Stage by path (`git add <path>...`). Avoid `git add -A` / `git add .` unless
  the user asked for everything, because they sweep in unrelated files.
- Split when the diff mixes concerns that a reviewer or `git bisect` would
  want apart: refactor vs behaviour change, formatting vs logic, dependency
  bump vs code that uses it. One cohesive change stays one commit; don't
  split for its own sake.
- Before committing, read `git diff --cached` once and check for secrets,
  debug leftovers, and unrelated churn.

## Non-interactive git

Agent shells have no TTY, so commands that open an editor or prompt hang.

- No `git add -p`, `git add -i`, `git restore -p`, `git commit` without a
  message, or `git commit -v`. Set `GIT_EDITOR=true` if a command might
  still open an editor (e.g. `git rebase --continue`).
- Multi-line message: `git commit -F - <<'EOF' ... EOF`, or repeat `-m`
  for subject and body paragraphs.
- Splitting hunks inside one file: write the hunks for this commit to a
  patch and stage them with `git apply --cached <patch>`; or temporarily
  edit the file to the intermediate state, stage it, then restore the rest.
  Check the result with `git diff --cached <file>`.
- Unstage: `git restore --staged <path>`.

## Message convention

1. Detect the convention: `git log --oneline -n 30` (and `CONTRIBUTING.md`,
   commitlint/commitizen config, or `AGENTS.md` if present).
2. If the history shows a consistent convention (Conventional Commits,
   `[area] Subject`, ticket prefixes, gitmoji, plain imperative), follow it,
   including scopes and casing it uses.
3. If there is no established convention (new repo, mixed or ad-hoc
   messages), use Conventional Commits. It gives readable history and works
   with changelog and release tooling.

Conventional Commits shape:

```text
<type>(<optional scope>): <imperative summary, ~50-72 chars>

<What changed and why, wrapped at ~72. Skip for trivial changes.>

<Footers: BREAKING CHANGE: ..., Refs: #123>
```

- Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`,
  `chore`, `style`, `revert`.
- Breaking change: `!` after the type/scope and/or a `BREAKING CHANGE:`
  footer.
- Body explains intent and effect for a reviewer, not an implementation
  diary.

Respect repo hooks (commitlint, pre-commit). If a hook fails, fix the cause
and commit again; don't bypass it with `--no-verify` unless the user asks.

## Checks

Run the repo's fast check (lint, typecheck, or the touched tests) once
before committing when the change is code and the repo has one; skip it for
docs-only commits. Don't run a full suite per commit.

## Report

Per commit: hash, subject, one line on what/why. Then list any changes you
left uncommitted and why.
