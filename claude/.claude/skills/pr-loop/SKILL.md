---
name: pr-loop
description: Take a change from plan to a reviewed PR, iterating with Repo Guardian -- plan, change, test, open the PR, wait for the review, fix what it finds and repeat until nothing needs changing. Use when Richard says "pr-loop", "/pr-loop", "work on issue N with repo guardian", "open the PR and handle the review", "repo guardian comment landed", "address the guardian comments", or wants a change carried through review on a GitHub repo that has Repo Guardian.
---

# PR loop

Carry one change from a request to a PR that Repo Guardian has reviewed, with every finding either fixed or explained.

Running this loop is the go-ahead to commit, push the PR branch, open the PR, and reply to and resolve the Guardian findings you skip. It does not cover merging (a merge may deploy), pushing to the default branch, or answering threads that people started.

If a PR is already open for the work (for example "a guardian comment landed"), check out its branch and start at step 5.

## 1. Plan

Read the request or issue and the code it touches. Settle anything that could be read more than one way before writing code, then state the plan in a few lines.

## 2. Change

Work on a feature branch. Cover behavior changes with tests.

## 3. Test

Run what CI runs (read the workflow files): format, lint, tests.

Tests rarely reach UI code, so also run the app and use the changed flow:

- Rebuild the binary you are about to start. Test and lint commands may leave a stale one behind.
- Use a copy of the data, and point mail and other outbound services somewhere harmless.

## 4. Open or update the PR

Commit and push following Richard's git conventions. Open the PR with `gh pr create` if there is none, linking the issue in the body. Later rounds are new commits on the same branch.

## 5. Review

From the PR branch, after pushing, run this in the background:

```bash
<skill-dir>/scripts/wait-review.sh <pr-number>
```

It waits for Guardian's review of your `HEAD` (usually under a minute on a re-push, up to ten on a new PR), then prints the verdict and every unresolved thread. Also check `gh pr checks <pr-number>`.

If it times out, say so. A missing review is not a clean one.

## 6. Fix

Guardian's findings are claims to check against the code, not orders. Judge each unresolved thread on whether it is true and whether it is worth fixing, then fix it (with a test where one can cover it) or skip it.

Anything that breaks behavior, security or data gets fixed. Nits are a judgement call, because every push costs another review that may bring new ones:

- Worth it: a user or maintainer would actually run into it, or it makes the code or its description wrong, and the fix is small and safe.
- Skip: taste, hypothetical cases, or a fix that adds more code or risk than the problem deserves.

A review that brings only nits worth skipping ends the loop.

A thread can be unresolved because its finding is new or because an earlier push did not satisfy it. Guardian resolves the ones it sees fixed, so leave those alone.

Close every skipped finding with its reason, so the PR shows it was weighed and not missed:

```bash
<skill-dir>/scripts/resolve-thread.sh <thread-id> "<why it is skipped>"
```

The reply is published under Richard's name: load the `richard-tone` skill, and keep it to the reason in a sentence or two. Resolving does not trigger a new review, so the last verdict can still read "Changes requested".

If anything changed, go back to step 3. The loop ends when the review of the current `HEAD` leaves nothing you intend to change and CI passes. "All good to merge" can still carry nits worth fixing.

## Report

The PR link, what each round fixed, what was skipped and why (point out anything above a nit), the state of the checks, and that the PR is not merged.
