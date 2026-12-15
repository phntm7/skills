---
name: mise-manage
description: >
  Manage mise tools and runtimes, project or global configuration, environments, tasks and lockfiles, and diagnose installation or supply-chain warnings.
---

# mise

Last verified: 2026-12-15 (mise 2026.12.7)

## Scope and trust

Inspect unfamiliar config and any scripts it sources before trusting or
executing it. Hooks, templates, env directives, tasks and install scripts can
run code. Interactive commands and `mise install`, `exec` or `run` can grant
trust automatically. `mise trust --show` inspects trust. Use `mise trust FILE`
only for a reviewed file.

`mise config` shows loaded files. Closer config overrides parent defaults.
Target the project `mise.toml` unless global behavior is intended. `mise use`
can write a parent config or the global config from home. Specify `--path`
to select a file. `-g` changes user defaults under `~/.config/mise/`.

## Commands

```bash
mise use --path mise.toml node@24   # install and record a major range
mise use --pin node@24              # write the exact resolved version
mise install                        # install configured tools
mise exec node@22 -- node -v        # one-off, no config edit
mise run TASK                       # run in the configured environment
mise outdated
mise up --dry-run TOOL              # preview one upgrade
mise up TOOL                        # stay in range, add --bump to rewrite it
```

Keep environment values in `[env]` and task definitions in `[tasks]`.
`mise unuse --no-prune TOOL` removes a request while retaining installations.
To check removal, inspect `mise ls --installed TOOL`. `mise ls --current`
includes configured versions that may be missing. Check the actual executable
with `mise which BIN` or `mise exec -- BIN --version`.

## Sources and reproducibility

`mise registry TOOL` lists backend choices. Prefer built-in `core` or `aqua`
with available signature and provenance checks, then `github` or `gitlab`
release assets. Ecosystem backends such as `npm`, `pypi`, `go` and `cargo`
add installer or runtime dependencies. Reserve `asdf` and `vfox` plugins for
reviewed exceptions. Avoid legacy `ubi`.

```toml
[settings]
minimum_release_age = "7d"
lockfile = true

[tools]
node = "24"
"npm:prettier" = "latest"
```

`minimum_release_age` filters ranges and `latest` where release dates exist.
Exact pins and locked versions bypass it. npm and PyPI also pass the cutoff
to supported resolvers for unpinned dependencies. A CLI override takes
precedence over per-tool and global settings.

`mise lock` records versions and supported checksums, URLs and dependency
graphs. `mise lock --bump TOOL` advances within range without installing.
Track `mise.lock` and generated `.mise/locks/` files, excluding local overrides.
`mise lock --check` checks completeness offline. `mise install --locked`
requires matching entries and may still download assets. Strict mode also
covers global tools by default. Use `[tool_config] locked = true` for one root.

See [backend options](references/backends.md) for build scripts or dependency
conflicts, [troubleshooting](references/troubleshooting.md) for resolution,
PATH and verification failures, and the [mise manual](https://mise.jdx.dev/)
for other commands.
