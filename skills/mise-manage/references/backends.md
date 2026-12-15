# Backend selection and install failures

`mise registry TOOL` lists choices in preference order. Check `mise backends ls`,
`mise settings get disable_backends`, `[tool_alias]` and `MISE_BACKENDS_<TOOL>`
when the chosen source is surprising. An explicit key such as `aqua:cli/cli`
selects a backend directly.

## Release binaries

- `aqua:OWNER/REPO` uses registry recipes and available signature or provenance checks. For missing assets or SLSA tags, compare the upstream release with the recipe before changing sources.
- `github:OWNER/REPO` and `gitlab:OWNER/REPO` select release assets. Private releases and rate limits may require configured credentials. Keep tokens out of logs.
- For a direct `http:` source, specify URLs and trusted checksums per platform. Check `os` restrictions if an entry silently disappears on another architecture.

## npm builds

`npm.package_manager` selects the installer. The default embedded aube can
install without the npm CLI. Shell-specific arguments only affect their
matching installer. Inspect `package.json` and the scripts it calls before
allowing a dependency build, since it executes package code.

```toml
[tools]
"npm:some-cli" = { version = "latest", allow_builds = ["esbuild"] }
```

The allowlist works with aube, aube_cli, pnpm and npm 11.16 or later. Older npm
and global Bun installs lack this scoped control. Switching installers can
avoid a blanket opt-in such as `--ignore-scripts=false` or Bun's `--trust`.

For a renamed package, check both registry names with `npm view PACKAGE version time --json`.
After updating the key, check the binary name and existing installs separately.
For example, `npm:@ampcode/cli` provides `amp`. Inspect the old key with
`mise ls --installed 'npm:@sourcegraph/amp'`.

## Python CLIs

`pypi:` installs an isolated CLI with uv or pipx. Existing `pipx:` keys still
work. Changing the prefix creates a separate install and lock entry.
`uvx = false` selects pipx and disables dependency graph locking.

A stable CLI can depend on a prerelease. For uv, constrain the specific
dependency if its release is acceptable. For example, this records an
explicit prerelease for a MarkItDown dependency.

```toml
[tools."pypi:markitdown"]
version = "latest"
extras = "all"
with = ["azure-ai-contentunderstanding==1.2.0b2"]
dependency_prereleases = "explicit"
```

`uvx_args` and `pipx_args` are for version-only installs and can prevent
locking. Avoid `--index-strategy unsafe-best-match` across indexes with
different trust levels. If a Python upgrade broke a virtualenv, identify its
interpreter and reinstall only the affected tool.
