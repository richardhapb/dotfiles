#!/usr/bin/env bash
# Wait for Repo Guardian's review of HEAD, then print it with the unresolved threads.
# Exit 2 when no review shows up in time.
set -euo pipefail

pr=${1:?usage: wait-review.sh <pr-number> [timeout-seconds]}
timeout=${2:-900}
head=$(git rev-parse HEAD)
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)

# Guardian may post under the PR author's account, so match the body, not the author.
filter=".[] | select(.commit_id == \"$head\" and (.body | contains(\"Guardian review\"))) | .body"

deadline=$((SECONDS + timeout))
while :; do
    review=$(gh api --paginate "repos/$repo/pulls/$pr/reviews" --jq "$filter") || review=""
    [[ -n $review ]] && break
    if ((SECONDS >= deadline)); then
        echo "No Guardian review of $head on PR $pr after ${timeout}s (is it pushed?)" >&2
        exit 2
    fi
    sleep 20
done

printf '%s\n\n## Unresolved threads\n' "$review"

gh api graphql --paginate \
    -F owner="${repo%/*}" -F name="${repo#*/}" -F pr="$pr" \
    -f query='
query($owner: String!, $name: String!, $pr: Int!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes { id isResolved path line comments(first: 20) { nodes { author { login } body } } }
      }
    }
  }
}' \
    --jq '.data.repository.pullRequest.reviewThreads.nodes[]
        | select(.isResolved | not)
        | "\n--- \(.path):\(.line // "outdated") (thread \(.id))\n"
          + ([.comments.nodes[] | "\(.author.login): \(.body)"] | join("\n"))'
