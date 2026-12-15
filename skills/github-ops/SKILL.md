---
name: github-ops
description: >
  Use gh to read remote GitHub files, search code and issues, diagnose Actions runs, inspect PR feedback, and manage authorized comments, reviews or releases.
---

# GitHub CLI

Last verified: 2026-12-15 (gh 2.107.0)

## Access and scope

Use local tools for a checkout and `gh` for remote data. Outside a checkout
pass `-R OWNER/REPO` to PR, issue, run and release commands. `gh repo view`
takes the repo positionally. `gh api` takes an explicit path or resolves
`{owner}/{repo}` from the checkout or `GH_REPO`.

Check `gh auth status` if access is unclear. Keep tokens out of output.
Leave interactive login and scope grants (`gh auth refresh -h github.com -s SCOPE`)
to the user. If auth is unavailable, label any unauthenticated public API
fallback and report inaccessible private data.

Confirm external writes unless the user already requested the specific action.
This includes publishing feedback, changing issues, rerunning or dispatching
workflows, and creating releases. Adding `-f` or `-F` to `gh api` defaults to
POST. Specify `-X GET` for query parameters on reads.

## Remote reads

```bash
gh repo view OWNER/REPO
gh api 'repos/OWNER/REPO/contents/DIR' --jq '.[].path'
gh api 'repos/OWNER/REPO/contents/PATH?ref=BRANCH' -H 'Accept: application/vnd.github.raw+json'
gh search code QUERY -R OWNER/REPO --json path,url
gh issue list -R OWNER/REPO --json number,title,labels
gh release view TAG -R OWNER/REPO --json body,assets
```

The raw header returns file contents directly, including private files.
For negative qualifiers use `gh search issues -- "crash -label:bug"`.
See [search limits](references/search.md) and [API pagination and GraphQL](references/api.md).

## PR feedback and CI

```bash
gh pr view 123 --json title,headRefOid,comments,reviews,reviewDecision
gh pr diff 123
gh api --paginate 'repos/{owner}/{repo}/pulls/123/comments' --jq '.[] | {id,path,line,body}'
gh pr checks 123 --json name,state,bucket,link
gh run view RUN_ID --log-failed
```

`comments` holds the conversation and `reviews` holds review submissions.
The pulls endpoint above returns inline comments. Use GraphQL `reviewThreads`
for resolution and outdated status. Pending checks exit 8. Tie failures to
the linked run, job and step. See [Actions logs and reruns](references/actions.md).

Pass multi-line bodies with `--body-file FILE` (or `-F -` from a heredoc); `\n` inside `-b "..."` is posted literally.

To edit a conversation comment, identify the numeric REST ID from its permalink
or the matching author, URL and body below. Another agent may have posted more
recently through the same account. If the match is ambiguous, stop before PATCH.

```bash
gh api --paginate 'repos/{owner}/{repo}/issues/123/comments' --jq '.[] | {id,html_url,author:.user.login,body}'
gh api -X PATCH "repos/{owner}/{repo}/issues/comments/${comment_id:?}" -F body=@comment.md
```

Inline edits use `pulls/comments/ID` instead. See [review threads and posting](references/pr-reviews.md).
