#!/usr/bin/env node
import { mkdirSync, readFileSync, renameSync, writeFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";

const SOURCE = "https://slopalytics.com/";
const CREDIT = "https://artificialanalysis.ai/";
const DAY = 24 * 60 * 60 * 1000;
const CACHE_DIR = join(process.env.XDG_CACHE_HOME || join(homedir(), ".cache"), "coding-benchmarks");
const CACHE_FILE = join(CACHE_DIR, "slopalytics-v1.json");
const HELP = `Usage: node compare_benchmarks.mjs --models 'name,name' [--effort high,max] [--fresh] [--json]
  --models   Display names or family slugs, punctuation insensitive. Quote * for wildcards.
  --effort   Comma-separated levels (default: all published levels).
  --fresh    Bypass the 24h cache. Failed refreshes use a flagged cache if available.
  --json     Include exact values, source and fetch dates, missing requests and stale flag.`;

function listOptionValues(values = []) {
  return [...new Set(values.flatMap(v => v.split(",")).map(v => v.trim()).filter(Boolean))];
}

function slugify(value) {
  return value.toLowerCase().normalize("NFKD").replace(/[\u0300-\u036f]/g, "")
    .replace(/\+/g, " plus ").replace(/[^a-z0-9*]+/g, "-").replace(/^-+|-+$/g, "");
}

function selectRows(models, patterns, efforts) {
  const selected = new Set();
  const unmatched = [];
  for (const pattern of patterns) {
    const re = new RegExp("^" + slugify(pattern).replaceAll("*", ".*") + "$");
    const matches = models.filter(m => re.test(slugify(m.name)) || re.test(slugify(m.family)));
    if (!matches.length) unmatched.push(pattern);
    else if (!efforts.length) matches.forEach(m => selected.add(m));
    else for (const effort of efforts) {
      const rows = matches.filter(m => m.effort === effort.toLowerCase());
      if (!rows.length) unmatched.push(pattern + "@" + effort);
      rows.forEach(m => selected.add(m));
    }
  }
  const rows = [...selected].sort((a, b) => a.name.localeCompare(b.name) || a.effortOrder - b.effortOrder)
    .map(m => ({
      id: m.id, model: m.name, effort: m.effort, deprecated: m.deprecated,
      coding_score: m.code?.intelligence ?? null, intelligence_index: m.intelligence,
      tokens_per_second: m.speed, coding_usd_per_task: m.code?.cost ?? null,
      input_usd_per_million: m.inputPrice, output_usd_per_million: m.outputPrice,
    }));
  return { rows, unmatched };
}

async function getText(url) {
  const response = await fetch(url, { redirect: "error", signal: AbortSignal.timeout(15000) });
  if (!response.ok) throw new Error(`HTTP ${response.status} for ${url}`);
  return response.text();
}

// The chart ships a literal in its hashed module. Convert its minified data
// tokens to JSON without importing or evaluating any downloaded JavaScript.
function parseSnapshot(script) {
  const match = script.match(/fetchedAt:[`"]([^`"]+)[`"],sources:\[[^\]]*\],sourceHash:[`"][^`"]+[`"],models:(\[.*?\])\}/s);
  const formula = script.match(/coding evals only: ([^`"]+?)\.[`"]/i)?.[1];
  if (!match || !formula) throw new Error("Slopalytics snapshot or coding methodology missing");
  const json = match[2].replace(/`([^`]*)`|"[^"]*"|([a-zA-Z]+)(?=:)|!([01])|(?<=:)\./g,
    (token, str, key, bool) => {
      if (str != null) return JSON.stringify(str);
      if (key) return JSON.stringify(key);
      if (bool) return String(bool === "0");
      return token === "." ? "0." : token;
    });
  return { source_at: match[1], formula, models: JSON.parse(json), fetched_at: new Date().toISOString() };
}

function validate(snapshot) {
  const { source_at, fetched_at, models, formula } = snapshot;
  const valid = models?.every(m =>
    [m.id, m.name, m.family, m.effort].every(v => typeof v === "string" && v.length > 0)
    && [m.intelligence, m.speed, m.inputPrice, m.outputPrice].every(v => v === null || Number.isFinite(v))
    && (m.code === null || [m.code?.intelligence, m.code?.cost].every(v => v === null || Number.isFinite(v))));
  if (!valid || !models.some(m => Number.isFinite(m.code?.intelligence) && Number.isFinite(m.speed))
      || !formula || ![source_at, fetched_at].every(t => Number.isFinite(Date.parse(t)))) {
    throw new Error("Invalid Slopalytics data");
  }
  return snapshot;
}

async function load(fresh) {
  let cached;
  try {
    cached = validate(JSON.parse(readFileSync(CACHE_FILE, "utf8")));
  } catch { /* Missing or damaged cache. */ }
  if (cached && !fresh && Date.now() - Date.parse(cached.fetched_at) < DAY) {
    return { ...cached, fromCache: true };
  }

  let snapshot;
  try {
    const html = await getText(SOURCE);
    const asset = html.match(/<script\b[^>]*\bsrc=["'](\/assets\/index-[\w-]+\.js)["']/)?.[1];
    if (!asset) throw new Error("Slopalytics chart module missing");
    snapshot = validate(parseSnapshot(await getText(new URL(asset, SOURCE))));
    if (cached && Date.parse(snapshot.source_at) < Date.parse(cached.source_at)) {
      throw new Error("Slopalytics returned an older snapshot");
    }
  } catch (error) {
    if (!cached) throw error;
    console.error("Refresh failed, using cached data:", error.message);
    return { ...cached, fromCache: true, refresh_error: error.message };
  }
  try {
    mkdirSync(CACHE_DIR, { recursive: true });
    const temp = CACHE_FILE + "." + process.pid;
    writeFileSync(temp, JSON.stringify(snapshot));
    renameSync(temp, CACHE_FILE);
  } catch (error) {
    console.error("Could not cache snapshot:", error.message);
  }
  return { ...snapshot, fromCache: false };
}

function printComparison(result) {
  const { source_at, fetched_at, stale, fromCache, formula, rows, unmatched } = result;
  console.log(`Slopalytics · Artificial Analysis | source ${source_at} | fetched ${fetched_at} | cache=${fromCache} stale=${stale}`);
  console.log("Coding score:", formula);
  console.log("Model | Effort | Code | Intelligence | tok/s | $/code task | $/M in/out");
  const fmt = (n, places) => n == null ? "—" : +n.toFixed(places);
  for (const r of rows) {
    console.log([r.model + (r.deprecated ? " (deprecated)" : ""), r.effort,
      fmt(r.coding_score, 1), fmt(r.intelligence_index, 1), fmt(r.tokens_per_second, 1),
      fmt(r.coding_usd_per_task, 3), [r.input_usd_per_million, r.output_usd_per_million].map(v => fmt(v, 5)).join("/")
    ].join(" | "));
  }
  if (unmatched.length) console.log("Unmatched:", unmatched.join(", "));
}

try {
  const { values } = parseArgs({ options: {
    models: { type: "string", multiple: true }, effort: { type: "string", multiple: true },
    fresh: { type: "boolean" }, json: { type: "boolean" }, help: { type: "boolean", short: "h" },
  } });
  if (values.help) {
    console.log(HELP);
  } else {
    const patterns = listOptionValues(values.models);
    const efforts = listOptionValues(values.effort);
    if (!patterns.length || (values.effort && !efforts.length)) throw new Error(HELP);
    const { models, ...meta } = await load(values.fresh);
    const stale = Boolean(meta.refresh_error) || Date.now() - Date.parse(meta.source_at) >= 7 * DAY;
    const result = { source: SOURCE, upstream: CREDIT, ...meta, stale, ...selectRows(models, patterns, efforts) };
    if (values.json) console.log(JSON.stringify(result));
    else printComparison(result);
  }
} catch (error) {
  console.error("coding-benchmarks:", error.message);
  process.exitCode = 1;
}
