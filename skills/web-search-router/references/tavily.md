# Tavily adapter

Last verified: 2026-12-15 (tvly 0.2.2; credits page re-read the same day).

Tavily covers news and finance search (dated results), targeted
extraction, site map and crawl, and cited research. Commands take `--json`
and `-o <file>`.

The installed `tvly` is the PyPI `tavily-cli` build, which upstream has
deprecated in favour of the npm CLI (`@tavily/cli`); every call prints that
warning on stderr. Switching is the user's call; don't install anything.

## Setup

- `tvly --status` shows version and auth. Auth: `TAVILY_API_KEY` or
  `tvly login`. Search and extract work unauthenticated under a rate cap;
  map, crawl and research need a key.
- `tvly init` installs Tavily's own agent skills and `tvly set-default`
  disables agents' built-in web search. Both rewrite agent config; run them
  only when the user asks.

## Credits

1 credit = $0.008 pay-as-you-go; 1,000 free credits/month.

- Search: basic 1, advanced 2 (per query).
- Extract: 1 per 5 successful URLs (2 with `--extract-depth advanced`);
  failures are free.
- Map: 1 per 10 pages, 2 per 10 with `--instructions`.
- Crawl: map + extract, about 3 credits per 10 pages basic, 5 advanced.
- Research: dynamic — `mini` 4–110, `pro` 15–250 credits. The default
  `auto` may pick `pro`, so always pass `--model`.

Budget controls are `--limit`, `--max-depth`, `--select-paths` and the
research model. An unconstrained depth-3 crawl of a large docs site burns
hundreds of credits; ask before crawls above ~100 pages or `pro` research
the user did not request.

## Search

```bash
tvly search "query" --max-results 5 --json
tvly search "Competitors of X" "X revenue 2026" "X recent news"   # up to 5 queries, run in parallel
tvly search "query" --depth advanced --chunks-per-source 3
tvly search "query" --topic news --time-range week
tvly search "query" --topic finance --include-answer advanced
```

- **Keyword-literal.** No intent inference: disambiguate the entity in the
  query. Seen: "Rust async traits" → the Rust video game and corrosion;
  "Нова пошта" → Wikipedia "Nova". Write "Rust language async traits",
  "Нова пошта доставка". Keep queries keyword-shaped and under 400 chars.
- **Regional queries**: write them in the local language or anchor with
  city/country terms. A Kyiv exchange-rate query in English drifted to
  Russian sites; the Ukrainian query found local pages. `--country <name>`
  only boosts — skip it for local-language queries and with `--topic news`
  (it drags in social noise).
- Split multi-facet questions into separate queries; pass up to 5 in one
  call (each billed).
- Depths: `ultra-fast`/`basic` return page summaries; `fast`/`advanced`
  return ≤500-char chunks reranked to the query (use for a specific fact).
- `--topic news` is a separate pipeline with publish dates and
  `--time-range`; use it for current events. General-topic results carry no
  dates. `--topic finance` for markets.
- Filters: `--include-domains` (≤300, wildcards like `*.gov`, path prefixes
  like `linkedin.com/in`), `--exclude-domains` (≤150),
  `--start-date`/`--end-date`.
- `--include-answer basic|advanced` composes a cited answer for the user;
  skip it when you reason over results. `--include-raw-content markdown` is
  search+extract in one call and can flood context.
- Terminal output trims each result to `--max-chars` (default 600); `--json`
  and `-o` keep it whole. `-o` with no value writes under `.tavily/` in the
  current directory.
- `score` (0–1) is query relevance, not correctness: filter around 0.5–0.7,
  then confirm entity identity. Dedupe mirror domains (`.com`/`.dev`/
  staging) by title.

## Extract

```bash
tvly extract URL1 URL2 --query "what you're looking for" --chunks-per-source 3 --json
tvly extract URL --format markdown --extract-depth advanced
```

Up to 20 URLs per call. `--query` returns only relevant chunks.
`--extract-depth advanced` for JS-heavy pages and tables. Anonymous: login
walls return nothing useful.

## Map and crawl

```bash
tvly map https://docs.example.com --no-external --select-paths "/docs/.*" --limit 50
tvly crawl https://docs.example.com --no-external --select-domains "^docs\.example\.com$" \
  --max-depth 2 --limit 30 --instructions "pages about authentication" \
  --chunks-per-source 3 --output-dir ./crawled
```

- Always bound scope with `--no-external` plus `--select-paths` or
  `--select-domains`: crawl follows external links by default, and even map
  drifted through redirects and sibling subdomains (a map of mise.jdx.dev
  pulled in asdf-vm.com).
- Start at `--max-depth 1–2`; `--limit` (default 50) caps pages.
- `--instructions` focuses the crawler (and doubles map cost); with
  `--chunks-per-source 1–5` crawl returns relevant chunks instead of whole
  pages.
- Map first to find the right section, then `extract` the few URLs you need
  or run a scoped crawl.

## Research

```bash
tvly research run "brief" --model mini --timeout 300 --json -o report.json
tvly research run "brief" --model pro --no-wait        # returns request_id
tvly research status <id>; tvly research poll <id>
tvly research run "brief" --model mini --output-schema schema.json
```

- `mini` handles scoped questions well (32 s, separated primary from
  secondary sources in the August benchmark); `pro` is multi-agent for
  multi-domain reports.
- Brief: goal, what is already known ("don't re-research X"), constraints,
  output format, and a request for primary-source citations.
- Run `mini` inline; submit `pro` with `--no-wait` and poll later. Default
  wait timeout 600 s.

Sources: https://docs.tavily.com/documentation/api-credits,
https://docs.tavily.com
