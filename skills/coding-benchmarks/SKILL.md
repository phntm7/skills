---
name: coding-benchmarks
description: >
  Compare coding models and reasoning efforts with Slopalytics when choosing
  a model for a programming task or weighing coding quality against speed and cost.
---

# Coding benchmarks

Last verified: 2026-12-15 (Node.js v26.15.0)

Read `~/.agents/model-policy.md` for the user's model traits, effort defaults,
review rules and shared quotas. Compare the candidates available for this task.

```bash
node <skill-dir>/scripts/compare_benchmarks.mjs --models 'name A,name B' --effort high,max
```

Use full display names or family slugs. Matching ignores case and punctuation.
Use a quoted `*` wildcard to discover variants. Omit `--effort` for all published
levels. `--json` includes unrounded metrics, row IDs and unmatched requests.

[Slopalytics](https://slopalytics.com/?chart=speed-intelligence) embeds a public
snapshot of [Artificial Analysis](https://artificialanalysis.ai/) data in its
chart module. No API key is needed. **Code** is Slopalytics' weighted coding
score using the formula printed above the rows. **Intelligence** covers broader
tasks. Output tokens/s measures generation speed. Compare USD per coding task
alongside input/output prices per million tokens because effort changes token use.

Give the model and effort, the trade-off that matters for the task, and the
source date. Flag missing scores (`—` or `null`), unmatched requests and stale
data. A different release or effort may have different results.

The local cache lasts 24 hours. `--fresh` requests a refresh. `stale=true` means
the source snapshot is at least seven days old or a failed refresh used cached
data. A recent fetch can still contain an old snapshot.
