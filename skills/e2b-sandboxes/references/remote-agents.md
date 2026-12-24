# Remote agents on E2B

The local agent creates sandboxes, hands out tasks, polls, sends follow-ups and merges.
Each remote agent is a normal headless Claude Code or Codex process.

## Sign in

### Claude subscription

1. The user runs `claude setup-token` locally and approves it in the browser. It prints
   a token valid for one year and does not save it.
2. Store it outside the repository, in a secret manager or a private shell file, under
   another name such as `CLAUDE_CODE_OAUTH_TOKEN_SANDBOX`. Exported under its real name,
   it would replace the login of the local Claude Code.
3. Pass it to the sandbox under the real name:

```bash
CLAUDE_CODE_OAUTH_TOKEN="$CLAUDE_CODE_OAUTH_TOKEN_SANDBOX" sbx.sh env "$id" CLAUDE_CODE_OAUTH_TOKEN
```

- Leave `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` and `ANTHROPIC_BASE_URL` unset in
  the sandbox. They take precedence over the subscription token.
- `claude --bare` ignores this token. Remote Control and claude.ai connectors do not
  work with it.
- Remote agents draw on the same usage limits as the user's local sessions, so ten
  parallel agents use them up about ten times faster.
- A personal subscription is for its owner's own work. To serve other people, use an
  API key.

Alternative: `e2b sandbox connect <id>`, run `claude`, then `/login`. The login lasts
as long as that sandbox and is copied to its forks.

### API keys

Claude Code reads `ANTHROPIC_API_KEY`; `codex exec` reads `CODEX_API_KEY`. Pass them the
same way.

Code in the sandbox can read any variable you pass. For untrusted code, use the secret
injection in `environments.md`.

## Run a task

Write the task to a file. The agent sees only this text and the uploaded files, so
include the goal, constraints, how to verify, and what to leave behind.

```bash
id=$(sbx.sh up --template claude --timeout 3600)
CLAUDE_CODE_OAUTH_TOKEN="$CLAUDE_CODE_OAUTH_TOKEN_SANDBOX" sbx.sh env "$id" CLAUDE_CODE_OAUTH_TOKEN
sbx.sh start "$id" 'claude --dangerously-skip-permissions -p --output-format json' task.md
sbx.sh wait "$id"            # exit 124: still running, call it again
sbx.sh logs "$id" > run.json
jq -r '.result, .session_id, .is_error' run.json
```

`--dangerously-skip-permissions` gives the agent full control of the sandbox. That is
the point of the sandbox, but the agent can still reach the internet and use every
credential you passed.

Codex:

```bash
id=$(sbx.sh up --template codex)
sbx.sh env "$id" CODEX_API_KEY
sbx.sh start "$id" 'codex exec --dangerously-bypass-approvals-and-sandbox --skip-git-repo-check --json -' task.md
```

The project's own `CLAUDE.md` or `AGENTS.md` is uploaded with the repository. Global
instructions, skills and MCP servers are not; copy those the task needs.

## Steer

Send a follow-up to the same conversation after a run ends:

```bash
sid=$(jq -r .session_id run.json)
echo 'Also cover the empty-input case.' |
  sbx.sh start "$id" "claude --dangerously-skip-permissions --resume $sid -p --output-format json" -
```

This also works after the sandbox was paused and resumed. To redirect an agent in the
middle of a run, stop it with `sbx.sh exec "$id" "pkill -f '[c]laude'"` and resume with
the new instruction. The brackets keep `pkill` from matching its own shell. For live
output use `--output-format stream-json --verbose` and read `sbx.sh logs`.

## Long runs

The timeout keeps counting while the agent works. Set `--timeout` above the expected
duration, up to the plan's limit (1 hour on Hobby). With `ontimeout pause` the process
freezes and continues when the next `exec` wakes the sandbox, so `sbx.sh wait` also
wakes it. An auto-resumed sandbox gets a short timeout (at least 5 minutes); keep
polling, or set a longer one with the SDK: `Sandbox.connect(id, { timeoutMs })`. A model request in flight
during a pause can fail; continue with `--resume`.

## Many agents

- Give each agent its own sandbox and its own copy of the code. Agents that edit one
  checkout overwrite each other.
- For the same starting point, prepare one sandbox (upload, install dependencies) and
  fork it: `e2b sandbox fork -n 5 --timeout 3600 <id>` prints the new IDs. Forks take a
  few seconds and are independent afterwards. Up to 20 per call.
- Split the work by files or modules, or give all agents the same task and pick the
  best result.
- Collect with `sbx.sh diff "$id" > "$id.patch"`. Check each with
  `git apply --check --3way`, apply them one by one, and run the tests locally after
  each one.
- If agents should push branches, pass a repository token limited to that repository.
- Start with two or three agents. Raise the number when limits and cost look right.

Read each patch before applying it. An agent's own report is not proof that its change
works.
