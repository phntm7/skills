# E2B environments

## Templates

A template is the image a sandbox starts from. Ready ones:

- `base`: Linux with Node, Python and git.
- `claude`: Claude Code, Node, git, jq, pnpm, Docker. 2 vCPU, 2 GiB RAM.
- `codex`: Codex CLI.

The user is `user`, the home directory `/home/user`; `sudo` works without a password.
CPU and RAM are fixed per template, so a bigger machine needs your own template:

```bash
# Claude Code, Codex, Playwright with Chromium
e2b template create agent-workspace --cpu-count 8 --memory-mb 8192 --path <skill-dir>/assets -d Dockerfile
sbx.sh up --template agent-workspace
e2b template list
```

To add the project's runtime and system packages, edit a copy of the Dockerfile in a
separate directory and pass that directory as `--path`. Rebuild to pick up
new versions of the agents.

`e2b sandbox snapshot create -n <name> <id>` turns a prepared sandbox into a template
without a Dockerfile. It keeps files, memory and processes, including any token you
passed. Remove it with `e2b sandbox snapshot delete`.

## Browser checks

There is no browser in the standard templates. Two options:

- **Headless Playwright.** Fits most checks of the agent's own work. The bundled
  `assets/Dockerfile` has it. In the `claude` template, install it with
  `npm i playwright && npx playwright install --with-deps chromium` (about a minute per
  sandbox). Start the app, open `http://localhost:<port>`, take a screenshot and copy it
  out with `sbx.sh get`.
- **Desktop.** The `@e2b/desktop` SDK starts a graphical desktop with a VNC stream, for
  computer-use agents or when the user wants to watch.

A cloud browser has none of the user's logins, and some sites block datacenter
addresses.

## Public URL

A server listening on port 3000 is at `https://3000-<sandbox-id>.e2b.app`, even if it
binds only to localhost. The project setting "Allow public traffic by default" decides
who can open it. Projects created before October 30, 2026 are usually **public**: anyone
with the address gets in.

- Before starting a sensitive service, turn that setting off, or create the sandbox with
  the SDK option `network: { allowPublicTraffic: false }`. Requests then need the header
  `e2b-traffic-access-token` with `sandbox.trafficAccessToken`.
- `e2b sandbox port-forward <id> 3000:3000` opens the port on the local machine. It does
  not close the public address.

## Docker

In the `claude` template start the daemon first, then use Docker as usual:

```bash
sbx.sh exec "$id" 'sudo dockerd > /tmp/dockerd.log 2>&1 & sleep 5; sudo docker run --rm hello-world'
```

## Network and secrets

Outbound internet is open by default. The SDK restricts it with `network.allowOut` and
`network.denyOut`.

E2B can add a credential to outgoing requests outside the sandbox, so code inside never
sees the value. SDK only:

```js
import { Sandbox, Secret } from 'e2b'

await Secret.create('github-token', process.env.GITHUB_TOKEN)
const sbx = await Sandbox.create('claude', {
  network: { rules: { 'api.github.com': [
    { transform: { headers: { Authorization: `Bearer ${Secret.fill('github-token')}` } } },
  ] } },
})
await Secret.destroy('github-token')   // when no longer needed
```

## Share files between sandboxes

- **Same starting state:** fork, or a template with the data baked in.
- **Code:** git branches or patches, one per agent.
- **Data and results:** object storage such as S3 or R2, or upload through the local
  machine. Give each agent its own output folder.
- **Volumes:** a persistent disk mounted into several sandboxes. Private beta; without
  access the API returns 403 "use of volumes is not enabled". Request it from E2B
  support.

## Alternative: Crabbox

[Crabbox](https://github.com/openclaw/crabbox) is a third-party CLI that syncs the
working tree, runs one command and deletes the sandbox:
`crabbox run --provider e2b -- npm test`. It suits test runs and works with several
providers. It does not manage remote agents.
