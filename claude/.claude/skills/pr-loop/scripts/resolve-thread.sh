#!/usr/bin/env bash
# Reply to a review thread, then resolve it.
set -euo pipefail

usage="usage: resolve-thread.sh <thread-id> <reply>"
thread=${1:?$usage}
reply=${2:?$usage}

gh api graphql -f thread="$thread" -f body="$reply" -f query='
mutation($thread: ID!, $body: String!) {
  addPullRequestReviewThreadReply(input: {pullRequestReviewThreadId: $thread, body: $body}) {
    comment { url }
  }
}' --jq '.data.addPullRequestReviewThreadReply.comment.url'

gh api graphql -f thread="$thread" -f query='
mutation($thread: ID!) {
  resolveReviewThread(input: {threadId: $thread}) { thread { isResolved } }
}' --jq '"resolved: \(.data.resolveReviewThread.thread.isResolved)"'
