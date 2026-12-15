---
name: codex
description: >
  Run the Codex CLI from another agent for non-interactive implementation, cross-family code review, or a follow-up in a specific Codex session.
---

# Codex CLI

Last verified: 2026-12-15 (codex-cli 0.177.4)

Read `~/.agents/model-policy.md` when choosing a model. Default to
`gpt-6.3-astra` at high effort, medium for simple tasks. Pass the effort
explicitly when local defaults differ. Use Codex for review only when a
different model family wrote the change.

## Execution

Give the goal, repository, allowed changes and expected output. Use a fresh
`-o` file per run for the final answer. `--json` streams JSONL events, including
the thread ID needed to resume the right session when jobs overlap.

```bash
result=$(mktemp "${TMPDIR:-/tmp}/codex.XXXXXXXX")
codex exec -C "$repo" -s workspace-write -m gpt-6.3-astra \
  -c 'model_reasoning_effort="high"' --json -o "$result" - < prompt.md
```

Even with a prompt argument, `codex exec` reads piped stdin for extra context.
A background job can hang waiting for EOF. Close stdin with `< /dev/null`
for argument prompts only. Keep stdin connected when supplying the prompt
through `-` as above.

```bash
followup=$(mktemp "${TMPDIR:-/tmp}/codex.XXXXXXXX")
codex exec resume -o "$followup" "${session_id:?}" "Summarize test failures" < /dev/null &
pid=$!
wait "$pid" && cat "$followup"
```

Use the original session UUID. `resume` has no local `-s` flag. Start a new
run if the follow-up needs different permissions. `--ephemeral` skips session
storage.

## Permissions and review

- Outside a git repository add `--skip-git-repo-check`.
- Use `-s read-only` for analysis and `-s workspace-write` for edits. Add a specific authorized writable directory with `--add-dir PATH`.
- For a workspace edit needing outbound access, add `-c sandbox_workspace_write.network_access=true`. Network access alone never warrants disabling the sandbox or approvals. Report blocked operations before widening access.
- Run `codex exec -C "$repo" -s read-only review --uncommitted` for local changes. Substitute `--base main` or `--commit SHA` for a branch or commit review.

Report the outcome or error, model, sandbox and session ID.
