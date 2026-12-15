---
name: himalaya-email
description: Read, search, draft, or send email and troubleshoot configured accounts with the Himalaya CLI.
disable-model-invocation: true
---

# Himalaya Email

Last verified: 2026-12-15 (himalaya 3.0.0)

## Read without changing flags

Check `himalaya --version` and `himalaya message read --help` when the build
is unknown. Prefer envelope metadata for summaries and a non-mutating body
read when available.

- **v3** leaves flags unchanged by default. Only `message read --seen` marks a message read. No restoration is needed for a normal read.
- **v2** uses `mailbox`, `--json` and `message add`. On builds where `message read` sets `\Seen`, use the fallback below if no preview exists.
- **v1** uses `folder`, `--output json` and `message save`. Use `message read --preview` where supported.

```bash
himalaya account list
himalaya -a "$account" -b "$backend" mailbox list
himalaya -a "$account" -b "$backend" --json envelope list -m "$box" -s 50 -p 1
himalaya -a "$account" -b "$backend" --json envelope search -m "$box" 'from:alice subject:invoice'
himalaya -a "$account" -b "$backend" --json message read -m "$box" "$id"
```

These examples use v3. Take `id` from the envelope in that mailbox. IMAP
uses numeric UIDs, JMAP and Gmail use provider IDs, Maildir uses filename
IDs, and Microsoft Graph uses opaque strings passed individually. Pin the
backend because `auto` can choose a different one per operation.

**Fallback for mutating v2 reads only.** Before reading, record the exact
IDs whose envelopes lack `seen` in `flags[].iana`. For a read-only request,
remove `seen` only from a previously unread message that this read marked.
Keep the same account, backend and mailbox. Skip unknown prior states and
report any restoration failure.

```bash
himalaya -a "$account" -b "$backend" flag remove -m "$box" -f seen "$previously_unread_id"
```

## Microsoft 365 and sending

If Exchange IMAP says `User is authenticated but not connected`, IMAP may
be disabled. Use configured `-b msgraph` with Graph mail permissions and
list mailboxes and IDs again. See [search syntax, JSON and auth failures](references/backends-and-troubleshooting.md).

For a draft preview use `himalaya -a "$account" message compose --to "$to" --subject "$subject" --body "$body"`
without `--save` or `--send`. Send only on explicit user intent. Confirm the
intended account and recipients from the request. `--send` delivers the
composition. `himalaya -a "$account" message send < message.eml` takes sender
and recipients from the raw headers, including Cc and Bcc.
