# Diagnosing mise failures

## Ignored release or missing version

Compare the effective cutoff, normal resolution and a lookup without the
age filter. These queries leave the install policy in place.

```bash
mise settings get minimum_release_age
mise latest TOOL
mise latest --minimum-release-age 0s TOOL
mise ls-remote TOOL
```

- Only the unfiltered lookup sees the release — the age policy is working. Check per-tool overrides and `minimum_release_age_excludes` before changing the policy.
- Neither sees it — check prerelease status, actual release dates, package renames and the selected registry. For stale metadata, `mise cache clear TOOL` refreshes just that tool. Compare with upstream before attributing the problem to a cache.
- Upstream has the release but installation fails — check private asset permissions, rate limits, lock entries, platform constraints and [backend options](backends.md).

## Verification and architecture

- SLSA failures mentioning `/releases/tags/OWNER/REPO@VERSION` can indicate a tag mismatch. Compare published tags and provenance with what the recipe requested. A checksum mismatch warrants investigating the artifact before changing its lock entry.
- For `no asset found`, compare the requested filename and architecture with the listed release assets. A stale aqua recipe may expect a pre-rename filename or `darwin-x86_64` on an arm64 Mac. Check a current recipe or the equivalent `github:OWNER/REPO` asset while preserving verification.
- For missing locked entries, use `mise lock --check` and preview `mise lock --dry-run --platform linux-x64,macos-arm64` with the target platforms. The preview can download files to compute hashes. Check whether the error concerns a global tool before editing a project lockfile.

## Wrong version on PATH

`mise which BIN` shows the selected executable, `mise where TOOL` its install
directory and `mise ls --current` the active requests. Compare with
`command -v BIN` in the failing shell. `mise doctor` diagnoses activation and
PATH issues. Use `mise reshim` for stale shims. In scripts without activation,
`mise exec -- COMMAND` loads the environment directly.

For ignored config, inspect `mise trust --show` and read the file and any
referenced code before granting trust. Check `MISE_ENV` and local overrides.
Files such as `.nvmrc` may require the tool in `idiomatic_version_file_enable_tools`.
