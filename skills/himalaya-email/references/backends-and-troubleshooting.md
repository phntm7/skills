# Himalaya search, JSON and backend errors

## Search and pagination

- v3 takes pimdir queries such as `'from:alice date:24h is:unread'`. Run `himalaya envelope search --help` for the support matrix. Graph ranks text matches by relevance and rejects flag filters such as `is:unread`. Use `envelope list` and filter locally when necessary.
- v2 uses `envelope search from alice and after 2026-01-01 order by date desc`. Date filters have day precision. On Graph builds without search support, page through `envelope list` and filter by sender, subject or date locally.
- On v3, pass `nextPage` back as `--page-token "$token"` until null. Exit 3 can mean partial results. Check `errors` before claiming coverage. `date` is the sender's timestamp and can be missing.
- To list unread IDs from a JSON page use `jq -r '.envelopes[] | select(.flags | arrays | all(.[]; type == "object" and has("iana") and .iana != "seen")) | .id'`. Treat malformed or missing flag data as unknown.

## Message bodies

- v3 `--json message read` exposes `.text` and `.html`. Inspect the local schema with `himalaya json-schema himalaya-message-read`. For an existing file, `himalaya --json message parse < message.eml` needs no mailbox access.
- In the v2 indexed format, read `.parts[.text_body[0]].body.Text` or use `html_body` for HTML. The same read side effects apply with JSON or raw output.
- `message read --raw` outputs RFC 5322 bytes. Adding `--json` on v3 encodes those bytes as base64 in `data`.

## Backend failures

- Unknown mailbox — use `mailbox list` on the selected account and backend. Quote names like `"Sent Items"`. IMAP commonly uses `INBOX` and Gmail IMAP uses `[Gmail]/…`. Graph folder IDs can be opaque.
- Unsupported operation — check that the account has the required backend and the command supports it. Changing backends requires fresh IDs.
- Microsoft 365 — Graph uses its own OAuth audience and permissions. Reading, updating flags and sending require different access. IMAP credentials alone do not grant Graph access.
- Broker or keychain failure — check the configured `token.command` or `password.command` executable and renew OAuth in the configured broker. Keep passwords and tokens out of arguments and logs.
- `ortie` broker (used by this machine's config) — himalaya has no login command. Renew with `ortie auth get` (or `ortie auth resume`) for the account and diagnose with `ortie token inspect -a ACCOUNT`; avoid `ortie token show`, which prints the raw token.
