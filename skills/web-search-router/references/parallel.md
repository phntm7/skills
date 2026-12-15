# Parallel adapter

Last verified: 2026-12-15 (parallel-cli 1.1.0; pricing page re-read the
same day).

Parallel has an excerpt-rich search index with a primary-source bias,
URL/PDF extraction, licensed entity data, row enrichment, deep research,
yes/no decisions, and monitors. Every command takes `--json`; async ones
take `--no-wait` and `-o`.

## Setup

- `parallel-cli auth` shows the credential source; `parallel-cli balance`
  the prepaid credit; `parallel-cli usage` billed usage.
- Auth: `PARALLEL_API_KEY` (wins) or `parallel-cli login` (device OAuth,
  stored in `~/.config/parallel-web-tools/auth.json`).

## Costs

- Search: `turbo`/`fast` $0.001, `basic` (CLI default)/`advanced` $0.005,
  10 results included, +$0.001 per extra result (`--max-results 20` on
  basic ≈ $0.015).
- Fetch/extract: $0.001 **per URL**.
- `decide`: $0.001 per request, up to 100 questions.
- Research processors (per run): `lite` $0.005, `base` $0.01, `core`
  $0.025, `core2x` $0.05, `pro` $0.10, `ultra` $0.30, `ultra2x` $0.60,
  `ultra4x` $1.20, `ultra8x` $2.40. `-fast` variants cost the same and run
  2–5× faster with slightly older data.
- `findall entity-search`: $0.005 incl. 100 results, then $0.00005 per extra
  result (up to 1,000).
- `findall run` (fixed + per match): `base` $0.25 + $0.03, `core` (default)
  $2 + $0.15, `pro` $10 + $1. `pro -n 100` is about $110.
- `enrich run`: processor price × rows (100 rows at `base` = $1, at `pro`
  = $10).
- `monitor`: per run, `lite` $0.003, `base` $0.01; hourly is ~$2–7/month.

Ask the user before `pro`+ research, any `pro` FindAll (the default 10
matches is about $20), `core` FindAll with a high `-n`, enrichment over hundreds of rows, or any monitor: these are large or
recurring charges.

## Search

```bash
parallel-cli search "OBJECTIVE: what you need and why, source/freshness preferences" \
  -q "keyword query one" -q "keyword query two" --mode basic --json
```

- The objective is self-contained natural language (max 5,000 chars) and
  carries source steering ("prefer official docs"). `-q` queries are 2–3
  keyword phrases of 3–6 words (max 5); no sentences, no `site:`.
- `--include-domains` is a hard allowlist: nothing else is searched. Prefer
  steering in the objective or `--exclude-domains`.
- `--location <iso2>` geo-targets; `--max-age-seconds N` (min 600) forces
  live content; `--disable-cache-fallback` errors instead of serving stale
  content; `--session-id` groups the search and fetch calls of one task;
  `--client-model <your model id>` tailors excerpts.
- **`--after-date` gotcha**: it is a hard filter over sparse publish
  metadata and often returns zero results on niche or fast-moving queries.
  Omit it and sort by `publish_date` yourself; an empty filtered result
  means "nothing indexed with a date", not "nothing exists".
- For live numbers, excerpts often point at the quote page without the
  number; fetch the top result.

## Fetch / extract

```bash
parallel-cli fetch URL1 URL2 --objective "what to pull from these pages" --json
parallel-cli fetch URL --full-content --full-content-max-chars 50000
```

Up to 20 URLs per call; JS pages and PDFs need no flag. With `--objective`
or `-q` you get ranked excerpts; `--full-content` adds the whole page.
Anonymous, so login walls return the logged-out view. In the 2026-08-18
benchmark it was one of two engines that got through idealista and other
bot-protected hosts; it caches aggressively (first fetch 41 s, repeats
under 1 s).

## Entity search, FindAll, enrich

```bash
parallel-cli findall entity-search "Senior PMs at AI startups" -t people -n 25
parallel-cli findall run "AI companies that raised Series A in 2026" --dry-run
parallel-cli findall run "..." -g base -n 25 -o findall.json
parallel-cli enrich suggest "Find the CEO and latest funding round" --source-columns '["company","website"]'
parallel-cli enrich run --source-type csv --source leads.csv --target out.csv \
  --intent "Find the CEO and latest funding round" --processor base-fast
```

- `entity-search` (`-t companies|people`, required) is the cheap ranked
  list; use it when a best-effort list is enough.
- `findall run --dry-run` previews the interpreted entity type and match
  conditions without charge; run it before any paid FindAll. The API
  lists a `preview` generator, but CLI 1.1.0 accepts only `base|core|pro`.
- Enrich: pass the fewest columns that identify each row (company +
  website); size the processor to the fields, not prestige.

## Research

```bash
parallel-cli research run "brief" -p core-fast --text -o /path/report --timeout 600
parallel-cli research run "brief" -p pro --no-wait --json     # returns trun_ id
parallel-cli research status <run_id>; parallel-cli research poll <run_id>
```

- CLI default processor is `pro-fast` ($0.10): pass `-p` deliberately.
  `core-fast` ($0.025) answered a multi-fact acquisition question correctly
  in 45 s in the August benchmark.
- **Output paths**: without `--no-wait`, results always land on disk —
  default `./parallel-research/<run_id>` in the current directory. Pass
  `-o <base>` (writes `<base>.json`, plus `<base>.md` with `--text`) outside
  the repo or in a scratch dir. Existing files are kept unless `--force`;
  prefer a fresh name.
- `--text` gives a cited markdown report (`--text-description` steers
  length/focus); default is API-chosen JSON.
- `--previous-interaction-id trun_...` continues from a prior run.
- Brief: entity, fields with formats (dates `YYYY-MM-DD`, units), "return
  null if unavailable", and primary-source verification. Citations and
  confidence come back automatically.
- Run `core-fast` or cheaper inline; submit `pro`+ with `--no-wait` and
  poll later.

## Decide

```bash
parallel-cli decide "Is Node 24 the current LTS line?" --json
parallel-cli decide --noul is_open="Is the store open on Sundays?" --state '{"store":"..."}'
```

Yes/no, choice, or score questions answered from current web evidence
with citations. Untested in the benchmarks.

## Monitor

```bash
parallel-cli monitor create "New AI funding announcements" --frequency 6h --processor lite
parallel-cli monitor create --type snapshot --task-run-id trun_abc --frequency 1d
parallel-cli monitor list; parallel-cli monitor events <id>; parallel-cli monitor cancel <id>
```

`event_stream` (default) tracks a query; `snapshot` re-runs a research
task and diffs it. Default frequency `1d`. Monitors bill every run until
cancelled, so get the user's consent before `create`, report the monitor
id, and `cancel` (irreversible) ones no longer needed.

Sources: https://docs.parallel.ai/getting-started/pricing,
https://docs.parallel.ai/search/advanced-search-settings.md
