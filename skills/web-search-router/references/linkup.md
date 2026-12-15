# Linkup adapter

Last verified: 2026-12-15 (linkup 1.4.1; pricing page re-read the same day).

Linkup does agentic search (cited answers, typed JSON, LinkedIn), fetch
(URL → markdown or typed JSON), autonomous research, and async batches.
Every command takes `--json`; `linkup <cmd> --help` has the full surface.

## Setup and limits

- `linkup config` shows auth; if the key is missing, ask the user to run
  `linkup setup`. Key: `LINKUP_API_KEY` (wins) or `~/.linkup/config`.
- Failed calls and empty results are not billed. An exhausted balance
  returns HTTP 429.
- Search and fetch allow 10 queries/second per organization; pace bulk
  work or submit it through `tasks`.

## Depth ladder

Take the first tier whose output meets the request:

1. `search --depth flash` or `fast` — keyword lookups, sub-second. Both
   ignore instructions: send short keyword queries (`NVIDIA Q4 2024
   revenue`). `flash` is new in 1.4.x and priced like `fast`.
2. `search` (standard, default) — one agentic pass; can fan out into
   parallel sub-searches and scrape one URL named in the query. $0.005 raw
   results, $0.006 answer or structured.
3. `search --depth deep` — sequential steps where one step's output feeds
   the next (find URL → scrape → extract), JS rendering, 5–30 s. Number the
   steps; it follows them literally. $0.05 raw, $0.055 answer or structured.
4. `research` — minutes of autonomous verified investigation, $0.25–2.50.

`fetch` reads one known URL; `tasks create` batches calls asynchronously at
the same per-call price.

## Search

```bash
linkup search "query" --output search-results --max-results 10 --json
linkup search "query" --include-domains github.com --schema '{"type":"object","properties":{...}}'
linkup search "query" --from-date 2026-01-01 --to-date 2026-03-31
```

- Output by consumer: you reason over results → `search-results` (raw
  sources, cheapest); answer goes to the user → `sourced-answer` (default;
  `--include-inline-citations` adds markers); code parses fields →
  `structured` (`--schema`/`--schema-file` implies it; `--include-sources`
  adds the source records).
- `--include-domains`/`--exclude-domains` take up to 100 domains each. Put
  dates in `--from-date`/`--to-date`, not in the query text; publish
  metadata is imperfect, so treat date filtering as approximate.
- Structured schemas: keep them shallow, mark only essential fields
  `required`, add `description` where a field name is ambiguous.
- Write standard/deep queries as retrieval instructions: what to find and
  which fields to extract with citations, not "tell me about X" or "how
  would one estimate X".

## LinkedIn (search only)

Fetch is anonymous and gets the login wall, so extract LinkedIn through
search. It needs the exact `linkedin.com/in/<slug>` or
`linkedin.com/company/<slug>` URL; short links and partial slugs fail.

- Profile, posts, comments: `linkup search "<url> Return the profile details."`
  (or `... Return the recent posts.` / `... Return the comments.`).
- Topic: `linkup search "Search for LinkedIn posts on <keyword>."`
- Unknown URL: `--depth deep` with "First find the LinkedIn profile for
  <person> at <company>. Then scrape that URL and return the profile
  details."

## Fetch

```bash
linkup fetch https://example.com --render-js
linkup fetch URL --mode pro --schema-file s.json --instructions "..." --json
```

- Price by mode × JS: standard $0.001, standard+JS or pro $0.005, pro+JS
  $0.01; a schema adds $0.001.
- `--instructions` (needs a schema, max 4,000 chars) covers rules a schema
  can't express (currency, which prices to keep). Markdown still comes back
  beside `data`; ungrounded fields are omitted, not invented.
- Near-empty markdown or "Loading..." → retry once with `--render-js`, then
  once with `--mode pro`. HTML over 20 MB, PDFs over 100 MB, and other
  binaries return 400.

## Research

```bash
linkup research "brief" --mode investigate --reasoning-depth M --json   # returns an id
linkup research get <id> --json                                        # status
linkup research get <id> --wait --timeout 900 --json                   # block
```

- Modes: `answer` (one verified answer to a hard question), `investigate`
  (deep on one entity), `research` (wide report across entities). `auto`,
  also the default, picks for you; name a mode when cost or output shape
  must be predictable.
- `--reasoning-depth` S $0.25, M $0.50, L $1.50, XL $2.50. **L is the CLI
  default**, so pass S or M unless the user wants a deliverable-grade report.
- A brief should name angles, entities, constraints, the output structure,
  and ask for primary-source verification. Domain and date filters work here
  too.
- From an agent, submit without `--wait` and poll between other work, or run
  the `--wait` call in the background. Poll at most 1 req/s.

## Batch tasks

```bash
linkup tasks create --file batch.json          # up to 100 per submission
linkup tasks create --file batch.json --wait
linkup tasks get <id>; linkup tasks list --status completed --type search
```

```json
[
  { "type": "search", "input": { "query": "Datadog pricing", "depth": "standard", "outputType": "searchResults" } },
  { "type": "fetch",  "input": { "url": "https://www.datadoghq.com/pricing/", "renderJs": true } }
]
```

- Search task input takes `query` (observed on CLI 1.0.2; passing `q`
  failed). Re-test if a batch fails on that field.
- Split >100 items into several batches. Submit dependent work (search
  results feeding fetches) only after the first batch completes.
- Results expire; persist them as soon as a batch completes.

## Recovery

- Save every async id (research, `tasks`, `--async` search/fetch) before
  polling. A timed-out `--wait` keeps running server-side; resume with
  `linkup research get <id> --wait` or `linkup tasks get <id>`.
- Failed tasks are free. Inspect each task's `error`, fix the cause (bad
  input, 429 balance, rate limit), and resubmit only the failed items once.
  If they fail again, report the error instead of looping.

## Index behaviour

- News-style queries surface fresh LinkedIn posts that are social, not
  citable: add `--exclude-domains linkedin.com` or name outlets.
- For live data (rates, prices), raw `search-results` can return years-old
  pages; `sourced-answer` reconciles dates better.
- Expect localized duplicates of one page (ja/pl/zh mirrors); dedupe by
  path before counting coverage.

Sources: https://docs.linkup.so/pages/sdk/cli/cli.md,
https://docs.linkup.so/pages/documentation/platform/pricing.md,
https://docs.linkup.so/pages/documentation/platform/rate-limits.md
