# Daytona environments

## Images

`--image` accepts an image built in the organization. `assets/Dockerfile` contains Node,
Claude Code, Codex, and Playwright with Chromium. Add the project's runtime and system
packages, then:

```bash
daytona image build agent-workspace --context <directory-with-Dockerfile>
daytona image create my-tools --ref docker.io/library/python:3.13   # from a registry
daytona image capture <sandbox-id> --name my-project-1              # from a prepared sandbox
daytona image list
daytona image delete <name> -y
```

To pick up new versions of the agents, build under a new name such as
`agent-workspace-2`, or delete the old image first: a name cannot be reused for changed
content. CPU and memory are set per sandbox, not
per image.

`capture` saves the disk only, including any token passed with `sbx.sh env`: capture
before passing credentials. A named image is kept, and billed, until you delete it.

## Browser checks

The default image has no browser. Two options:

- **Headless Playwright.** Fits most checks of the agent's own work and is part of the
  bundled image. Start the app, open `http://localhost:<port>`, take a screenshot and
  copy it out with `sbx.sh get`.
- **Desktop.** Daytona has a graphical desktop with VNC and a Computer Use API, for
  computer-use agents or when the user wants to watch. See `daytona docs --full`.

A cloud browser has none of the user's logins, and some sites block datacenter
addresses.

## Public URL

`daytona sandbox port expose <id> 3000` returns JSON with a `url`. It is private by
default. Add `--public` only for content that anyone may see.

## Docker

Use an image that contains the Docker daemon:

```bash
daytona image create dind --ref docker:dind
daytona sandbox create --image dind --lifecycle-timeout 2h --on-lifecycle-timeout delete
daytona sandbox docker status <id> --wait
daytona sandbox exec <id> --shell -- 'docker run --rm hello-world'
```

## Network and secrets

Outbound internet is open by default. Restrict it at creation with
`--allow-domain example.com` (repeatable) or `--block-all`, or later with
`daytona sandbox network-policy`.

Daytona can keep a credential outside the sandbox. The sandbox sees a placeholder, and
the real value is inserted into HTTPS requests to the allowed host only:

```bash
daytona secret list                     # pick a name that is not taken
printf %s "$GITHUB_TOKEN" | daytona secret set TASK42_GITHUB_TOKEN --stdin --allowed-domain api.github.com
daytona sandbox create --secret TASK42_GITHUB_TOKEN ...
daytona secret delete TASK42_GITHUB_TOKEN -y       # when the task is done
```

`secret set` silently replaces an existing secret with the same name, so use a name
specific to the task and delete only the secret you created.

## Share files between sandboxes

- **Same starting state:** fork, or an image with the data baked in.
- **Code:** git branches or patches, one per agent. Do not put a git checkout on a
  shared volume.
- **Data and results:** a bucket volume, with one output folder per agent.

```bash
daytona volume create shared --type bucket
sbx.sh up --volume shared:/shared ...        # read and write
sbx.sh up --volume shared:/shared:ro ...     # read only
```

A sandbox with a volume cannot pause or fork. Prepare and capture the image without the
volume, then attach it to the sandboxes started from that image.

A bucket volume is object storage behind a file system. Writes from one sandbox show up
in the others, but `git clone` onto it fails with an I/O error, and databases do not
work either. The other type, `disk`, may return 403 `FEATURE_NOT_ENABLED` until Daytona
enables it for the organization. It gives each sandbox a local copy that is synced, so
it is not a live shared folder.

## Older platform (v0)

Daytona's previous platform has a separate dashboard (app.daytona.io) and CLI
(`brew install daytonaio/cli/daytona-v0`, then `daytona-v0 login --api-key <key>`). Its
limits and behaviour differ: lower tiers get smaller sandboxes and can reach only an
allowlist of internet hosts, and containers cannot pause or fork. Older articles and
tools often describe v0. Use v2 for new work.

## Alternative: Crabbox

[Crabbox](https://github.com/openclaw/crabbox) is a third-party CLI that syncs the
working tree, runs one command and deletes the sandbox:
`crabbox run --provider daytona -- npm test`. It suits test runs and works with several
providers, but its Daytona provider uses the v0 platform.
