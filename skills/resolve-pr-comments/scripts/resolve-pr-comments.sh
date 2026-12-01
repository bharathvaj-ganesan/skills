#!/usr/bin/env bash
# Resolve every unresolved review thread on a GitHub pull request using the gh CLI.
# Each thread gets an "auto closed" reply, then is resolved. No filtering, no prompts.
#
# Usage:
#   resolve-pr-comments.sh [PR] [-R OWNER/REPO] [--dry-run]
#
#   PR                PR number, URL, or branch. Defaults to the PR for the current branch.
#   -R, --repo REPO   OWNER/REPO, when not running inside the repo.
#   --dry-run         List the threads that would be closed; change nothing.
#
# Requires: gh (authenticated, with write access to the repo).

set -euo pipefail

MESSAGE="auto closed"

usage() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

pr_arg=""
dry_run=0
repo_flag=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=1 ;;
    -R|--repo) repo_flag=(--repo "${2:?--repo needs OWNER/REPO}"); shift ;;
    -h|--help) usage 0 ;;
    -*) echo "Unknown option: $1" >&2; usage 1 ;;
    *) pr_arg="$1" ;;
  esac
  shift
done

command -v gh >/dev/null || { echo "gh CLI not found. Install: https://cli.github.com" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "gh is not authenticated. Run: gh auth login" >&2; exit 1; }

# Resolve PR -> owner, repo, number (works for number, URL, branch, or current branch).
pr_url=$(gh pr view ${pr_arg:+"$pr_arg"} ${repo_flag[@]+"${repo_flag[@]}"} --json url --jq .url)
if [[ ! "$pr_url" =~ github\.com/([^/]+)/([^/]+)/pull/([0-9]+) ]]; then
  echo "Could not parse PR URL: $pr_url" >&2; exit 1
fi
owner="${BASH_REMATCH[1]}"; name="${BASH_REMATCH[2]}"; number="${BASH_REMATCH[3]}"
echo "PR: $pr_url"

threads=$(gh api graphql --paginate \
  -F owner="$owner" -F name="$name" -F number="$number" \
  -f query='
query($owner: String!, $name: String!, $number: Int!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved path line originalLine
          comments(first: 1) { nodes { author { login } url } }
        }
      }
    }
  }
}' --jq '.data.repository.pullRequest.reviewThreads.nodes[]
  | select(.isResolved | not)
  | [.id, (.comments.nodes[0].author.login // "ghost"), (.path // "-"),
     ((.line // .originalLine // "") | tostring), (.comments.nodes[0].url // "")]
  | @tsv')

total=0; closed=0; failed=0
while IFS=$'\t' read -r id author path line url; do
  [[ -z "$id" ]] && continue
  total=$((total + 1))
  label="$path${line:+:$line} (@$author)"

  if [[ $dry_run -eq 1 ]]; then
    echo "  would close    $label  $url"
    continue
  fi

  if ! gh api graphql -f id="$id" -f body="$MESSAGE" -f query='
mutation($id: ID!, $body: String!) {
  addPullRequestReviewThreadReply(input: {pullRequestReviewThreadId: $id, body: $body}) { comment { id } }
}' >/dev/null 2>&1; then
    echo "  WARN reply failed, resolving anyway  $label" >&2
  fi

  if gh api graphql -f id="$id" -f query='
mutation($id: ID!) { resolveReviewThread(input: {threadId: $id}) { thread { isResolved } } }' >/dev/null 2>&1; then
    echo "  closed         $label"
    closed=$((closed + 1))
  else
    echo "  FAILED         $label  $url" >&2
    failed=$((failed + 1))
  fi
done <<< "$threads"

echo "Review threads: $total unresolved, $closed closed, $failed failed"
[[ $dry_run -eq 1 ]] && echo "(dry run — nothing changed)"
[[ $failed -eq 0 ]]
