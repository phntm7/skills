# Remote agents on Daytona

The local agent creates sandboxes, hands out tasks, polls, sends follow-ups and merges.
Each remote agent is a normal headless Claude Code or Codex process. The examples use
the `agent-workspace` image from `assets/Dockerfile`, which contains both.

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

Alternative: open a shell with `daytona sandbox ssh <id>`, run `claude`, then `/login`.
The login lasts as long as that sandbox and is copied to its forks.

### API keys

Claude Code reads `ANTHROPIC_API_KEY`; `codex exec` reads `CODEX_API_KEY`. Pass them the
same way.

Code in the sandbox can read any variable you pass. For untrusted code, use the secret
injection in `environments.md`.

## Run a task

Write the task to a file. The agent sees only this text and the uploaded files, so
include the goal, constraints, how to verify, and what to leave behind.

```bash
id=$(sbx.sh up --image agent-workspace --timeout 6h)
CLAUDE_CODE_OAUTH_TOKEN="$CLAUDE_CODE_OAUTH_TOKEN_SANDBOX" sbx.sh env "$id" CLAUDE_CODE_OAUTH_TOKEN
sbx.sh start "$id" 'IS_SANDBOX=1 claude --dangerously-skip-permissions -p --output-format json' task.md
sbx.sh wait "$id"            # exit 124: still running, call it again
sbx.sh logs "$id" > run.json
jq -r '.result, .session_id, .is_error' run.json
```

Sandboxes run as root by default, and Claude Code refuses
`--dangerously-skip-permissions` as root unless `IS_SANDBOX=1` is set. The flag gives
the agent full control of the sandbox. That is the point of the sandbox, but the agent
can still reach the internet and use every credential you passed.

Codex:

```bash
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
  sbx.sh start "$id" "IS_SANDBOX=1 claude --dangerously-skip-permissions --resume $sid -p --output-format json" -
```

To redirect an agent in the middle of a run, stop it with
`sbx.sh exec "$id" "pkill -f '[c]laude'"` and resume with the new instruction. The
brackets keep `pkill` from matching its own shell. For live output use
`--output-format stream-json --verbose` and read `sbx.sh logs`.

## Long runs

`sbx.sh up` sets a wall-clock limit (`--timeout`, default 2h) after which the sandbox
pauses with all files and processes. Set it above the expected duration. If it paused,
run `daytona sandbox resume <id>` and continue polling. A model request in flight during
a pause can fail; continue with `--resume`.

## Many agents

- Give each agent its own sandbox and its own copy of the code. Agents that edit one
  checkout overwrite each other.
- For the same starting point, prepare one persistent sandbox (upload, install
  dependencies) and fork it once per agent: `daytona sandbox fork <id> --name <name>`.
  Forks are independent afterwards. A sandbox with a volume cannot be paused or forked.
- Split the work by files or modules, or give all agents the same task and pick the
  best result.
- Collect with `sbx.sh diff "$id" > "$id.patch"`. Check each with
  `git apply --check --3way`, apply them one by one, and run the tests locally after
  each one.
- If agents should push branches, pass a repository token limited to that repository.
- Start with two or three agents. Raise the number when limits and cost look right.

Read each patch before applying it. An agent's own report is not proof that its change
works.
