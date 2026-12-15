---
name: web-search-router
description: >
  Route web search, extraction, crawling, entity lookup, or monitoring to the
  Linkup, Parallel, Tavily, TinyFish, or Firecrawl CLIs. Use when the user
  names one of them, or for bot-protected pages, schema extraction, LinkedIn,
  batch or entity lookups, monitoring, or cost-controlled crawls.
---

# Web search router

Last verified: 2026-12-15 (linkup 1.4.1, parallel-cli 1.1.0, tvly 0.2.2,
tinyfish 0.59.0, firecrawl 1.30.0; vendor pricing pages re-read the same
day). Routing evidence: benchmark rounds of 2026-08-04/05 and 2026-08-18 in
[references/benchmark-findings.md](references/benchmark-findings.md).

## When to use it

Routine lookups — a fact, a docs page, today's news — go through the
client's built-in web search and fetch: free, no CLI. Use this router for
bot-protected pages, typed fields from a page, LinkedIn, batch or entity
lookups, recurring monitoring, cost-controlled crawls, or when the user
names an engine.

Pick one route below, then read only that engine's adapter before running
it:

- Linkup → [references/linkup.md](references/linkup.md)
- Parallel → [references/parallel.md](references/parallel.md)
- Tavily → [references/tavily.md](references/tavily.md)
- TinyFish, Firecrawl → commands in this file.

Done means the requested fields or citations are returned, or the terminal
error plus the fallback you tried. Name any paid or recurring cost before
running it (research tiers, FindAll, enrichment over many rows, monitors,
large crawls).

## Routes

| Task | Route |
| ---- | ----- |
| Quick fact, built-in search unavailable or too thin | **TinyFish** search (free within rate limits) with `--location` set to the task's country |
| Library behaviour, API contract, error message, known bug | **Firecrawl** `developer` (GitHub issues, merged PRs, READMEs, curated docs) |
| News, current events | **Tavily** `--topic news`; for regional news query in the local language without `--country` |
| Live numbers (rates, prices) | Tavily or Linkup `sourced-answer`; Parallel excerpts often need a follow-up fetch |
| LinkedIn profile, posts, comments | **Linkup** search — Firecrawl refuses LinkedIn, anonymous fetchers hit the login wall |
| Entity lists, firmographics, people search, row enrichment | **Parallel** `findall` / `enrich` (licensed data) |
| Map a site or crawl a docs section | **Tavily** map/crawl with bounds, or **Firecrawl** `map --search` / `--sitemap only` |
| Find a page, scrape it, extract, in one call | **Firecrawl** `search --scrape` or **Linkup** `--depth deep` |
| One fact inside a big or JS-heavy page | Tavily `extract --query`, Parallel `fetch --objective`, or TinyFish `--highlights` |
| Full page as markdown, incl. PDFs | TinyFish fetch (free), then Linkup fetch ($0.001); check the text is not raw `%PDF` bytes |
| **Bot-protected site** (idealista, glassdoor, booking, zillow) | **Firecrawl** `scrape` first, **Parallel** fetch second; record what failed |
| **Typed fields from a page** | protected → Firecrawl `scrape --format json --schema`; reachable → Linkup `fetch --schema` or `search --schema` |
| Geo or source-type filters | Firecrawl `--location`/`--country` and `--categories github,research,pdf,developer,gov` |
| Monitoring, webhooks | **Parallel** `monitor` (recurring cost — get consent first) |
| Offloaded research | scoped: Parallel `core-fast` or Tavily `mini`; broad: Parallel `pro`+, Tavily `pro`, Linkup `investigate`/`research` (EU/LinkedIn-heavy) — confirm cost |
| Bulk lookups | **Linkup** `tasks` (100 per batch), **Parallel** fetch (20 URLs/call), TinyFish fetch (many URLs, free); Firecrawl free tier runs 2 at a time |

Rough cost order per call: TinyFish $0 < Parallel turbo/fast search and
fetch, Linkup standard fetch ($0.001) < Linkup standard search and Parallel
basic ($0.005) < Tavily search ($0.008–0.016) < Linkup deep ($0.05) <
research tiers ($0.005–2.50).
Exact prices sit in each adapter.

Climb tiers only when the cheaper result is insufficient. Cross-check with a
second engine when a load-bearing fact comes from one weak or stale source,
or sources disagree; their indexes differ enough that agreement means
something.

## TinyFish

```bash
tinyfish search query "..." --location <iso2 code for the task, e.g. ua>
tinyfish fetch content get URL1 URL2 --format markdown
tinyfish fetch content get URL --highlights "what to find" --max-snippets 5
```

- Google-SERP mirror: ~1–1.5k chars of snippets per search, dates on some
  results, no page content. Highest precision per token in the August
  round.
- Pass `--location` explicitly. In the August round only ISO alpha-2 codes
  took effect and locationless calls anchored to a random US city.
- Free within 30 searches/min and 500/hr, 150 fetch URLs/min and
  1,000/day. `tinyfish wallet status` lists the account's meters; paid
  products (`agent`, `research` $2–3/run, `monitor` $0.005/run) bill the
  wallet.
- The August round got raw `%PDF` bytes from fetch; current docs claim PDF
  text — check the output.
- `tinyfish connect` and `config-claude` rewrite agent config; run them only
  on request.

## Firecrawl

```bash
firecrawl scrape URL --only-main-content
firecrawl scrape URL --format json --schema '{"type":"object","properties":{...}}'
firecrawl search "..." --limit 3 --scrape --scrape-formats markdown
firecrawl developer "asyncio TaskGroup swallows cancellation" --limit 10
firecrawl map https://site --search "pricing" --limit 50
```

- Credits: search 2 per 10 results; scrape 1/page (PDF 1 per parsed page,
  cap with `--max-pages`); `--format json` +4/page; map 1 per call. Free
  plan: 1,000 credits/month, concurrency 2. `firecrawl credits` shows usage.
- Multi-URL `scrape` prints nothing and writes `.firecrawl/<host>.md` into
  the current directory: pass one URL per call or `-o` a path outside the
  repo.
- `search --location "Lisboa,Portugal" --country PT` geo-targets; `--tbs
  qdr:w` limits by time; `--categories` hard-filters source types.
- Refuses LinkedIn by policy. `firecrawl research search-papers` returned
  HTTP 401 on this account in August; `developer` worked.
- `firecrawl init`, `setup`, `make` and `launch` change agent integrations;
  run them only on request.
