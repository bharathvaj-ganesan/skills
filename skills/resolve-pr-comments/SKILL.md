---
name: resolve-pr-comments
description: Auto-close every unresolved review comment thread on a GitHub pull request with the gh CLI — replies "auto closed" on each thread, then resolves it. Use when the user asks to close, resolve, or clear PR comments/threads.
---

# Resolve PR Comments (gh)

Use this skill when the user asks to **close / resolve / clear** the comments on a PR.

## Requirements

- `gh` installed and authenticated (`gh auth status`) with write access to the repo
- Run inside the repo, or pass `-R OWNER/REPO`

## Behavior

The script is blind by design: it closes **every** unresolved review thread on the PR, with no filtering and no confirmation. For each thread it:

1. Posts a reply: `auto closed`
2. Resolves the thread

If the reply fails, the thread is still resolved (a warning is printed).

## Workflow

1. Work out the PR: a number, URL, or branch from the user; otherwise the current branch's PR.
2. Run the script directly — no preview step.
3. Report the counts from the summary line. If any failed, say so and show the failing lines.

## Script

`scripts/resolve-pr-comments.sh` (path relative to this skill's folder):

```sh
bash scripts/resolve-pr-comments.sh              # current branch's PR
bash scripts/resolve-pr-comments.sh 123
bash scripts/resolve-pr-comments.sh https://github.com/acme/api/pull/42
bash scripts/resolve-pr-comments.sh 123 -R acme/api
bash scripts/resolve-pr-comments.sh 123 --dry-run   # only if the user asks to preview
```

Exit code is non-zero if any thread failed to resolve.

## Notes

- Only inline review threads can be resolved. Top-level PR conversation comments have no resolved state on GitHub and are left alone.
- Resolving needs write access; on forks or restricted repos the calls fail and are reported as `FAILED`.
