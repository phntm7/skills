---
name: playwriter
description: >
  Automate the user's signed-in Chrome with Playwriter for UI tests, JavaScript-rendered pages, screenshots, and frontend debugging.
---

# Playwriter

Last verified: 2026-12-15 (playwriter 0.15.1)

## Session and tab ownership

Each session has private, persistent `state`. Chrome tabs and logins are shared
with the user and other agents. Create a session per task and use its ID for
every execution. A tab group is just a label.

```bash
sid=$(playwriter session new --tab-group docs)
playwriter -s "$sid" -e 'state.page = await context.newPage(); await state.page.goto("https://example.com", { waitUntil: "domcontentloaded" })'
playwriter -s "$sid" -e 'console.log(state.page.url(), await snapshot({ page: state.page }))'
```

Keep using `state.page`. Don't rely on a global `page` (reading it throws in
0.15.x); existing blank tabs may belong to someone else. Only work in an existing tab when the user identifies it for
the task. Leave that tab open. Avoid `bringToFront()` and never close the
shared context or browser.

## Running snippets

Batch deterministic setup and reads. Observe the result after uncertain
transitions and consequential writes, especially before retrying a submission.
For a timeout, look for redirects, overlays or a missing readiness signal.
Collect buffered console logs when diagnosing failures.

```bash
playwriter -s "$sid" -e 'console.log(await getLatestLogs({ page: state.page, sinceLastCall: true }))'
playwriter -s "$sid" --timeout 30000 -f test.js
```

- `-e` takes JavaScript. Single-quote it in the shell or use `-f` for complex quoting. The default execution timeout is 10,000 ms. Throw to fail a test.
- `snapshot` returns locators and usually shows diffs after the first call. Pass `search: /pattern/i` to filter or `showDiffSinceLastCall: false` for full output.
- For article text use `getPageMarkdown({ page: state.page })`. For layout use `inspect` or `state.page.screenshot({ path: "/absolute/path/shot.png", scale: "css" })`.
- The relay requires `getCDPSession({ page: state.page })` for CDP. Run `playwriter skill` for current helpers and recording options.

## Cleanup and recovery

Remove listeners you attached and close only pages you opened, including
popups you can attribute to your actions. For the new page above, finish with

```bash
playwriter -s "$sid" -e 'await state.page.close()'
playwriter session delete "$sid"
```

If disconnected, check `playwriter browser list` and whether the extension is
enabled. `playwriter session reset "$sid"` invalidates page handles. Reconnect
only to a tab you can identify as yours or open a fresh page. `playwriter logfile`
locates relay logs.
