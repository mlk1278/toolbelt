---
name: pr-monitor
description: Use when a reviewed branch needs its pull request, or a chain of dependent pull requests, published and carried through CI, review providers, and fixes to merge.
---

# PR Monitor

Carry one chain of stacked PRs, or a set of independent PRs, to merge. A chain has exactly one monitor. Run this skill's scripts with `bash scripts/<name>`.

## Policy

Read `.toolbelt/pr-policy.md` at the repository root when present; it overrides this skill. That file names the review providers, the PR-state and wait commands, and the timeouts. Without a policy file, a PR is ready to merge when CI is green at the exact head, no review thread is unresolved, and no review requests changes. Request only the providers the policy names.

## Publish

For an unpublished branch, run finishing-a-development-branch on the pull-request route with the caller's target base. Do not run local tests, because the `Review:` record at head is the gate evidence and CI is the merge gate. When there is a ledger, append the boundary's state record with the PR number and `state open` using `bash ../delivery/scripts/ledger-append`.

## Each round

1. Check PR state via `bash scripts/pr-state <PR>` or policy command (exit 2 or 3 means unknown, never clean). Resolve conflicts first so CI schedules. Sync before final verification and publication; on an open PR, avoid mid-review syncs except on conflict or when policy requires.
2. Request each policy provider once per head (on open and every push, fix, or rebase). A docs-only push per finishing-a-development-branch carries completed reviews forward.
3. A provider completes once its review covers the current head; on timeout (default 20 minutes), failure, skip, or rate-limit, drop it for that head and note the fallback in the PR body.
4. Read a failing check's log before rerunning it; rerun only when the cause is outside the PR.
5. Once awaited providers finish, evaluate every finding with toolbelt:receiving-code-review: fix real findings and siblings. Never rebut a confirmed bug in this PR's new capability because no UI or caller exposes it yet; fix it in place (or block and escalate on a design change) rather than spawning a follow-up PR. Before pushing fixes, run the project's checks for the fix and affected callers, including startup tests when wiring changes, and batch fixes into one push. Reply on the comment's thread and resolve it without pausing when a finding is factually wrong (with code evidence, including when the claimed bug cannot occur even via the intended entry point), or when it is implausible or over-engineered and touches no data, security, money, or confirmed step 5 bugs (with the proportionality rationale); fix every other finding. The providers' next round is the re-review.
6. After two provider rounds, move non-top-two findings touching no data, security, money, or step 5 bugs to `## Follow-ups` in the PR body and resolve them, unless policy forbids it.
7. A finding that changes the design, or a PR that diverged from its plan, blocks that PR; record why in the ledger and continue the rest.
8. When nothing is actionable, run one wait call (policy wait command or 180 seconds) and wait again in the same turn rather than returning. Give every shell command, including waits, a timeout of at most 10 minutes.

## Chains

- Give all attention to the lowest unmerged PR, and fix nothing above it until it merges.
- Fix a finding in the lowest PR whose diff contains the code. Then rebase each PR above it upward, one at a time, with `git rebase --onto <parent-new-head> <parent-old-head> <branch>`, and push with `--force-with-lease`.
- Only the monitor moves a published branch. Append `Boundary <N>: rebased <old SHA> → <new SHA>` to the ledger after each rebase.
- Merge bottom-up: squash-merge the bottom PR and delete its branch. Confirm the next PR's base with `gh pr view --json baseRefName`, or update it with `gh pr edit --base`. Rebase it with `git rebase --onto <base-branch> <merged-pr-old-head> <branch>`, then propagate upward.
- If a rebase hits a conflict, run `git rebase --abort` and mark that PR blocked with the conflicting paths.
- A blocked or closed-unmerged PR blocks every PR above it in its chain.

## Merge and return

Merge a PR when its head has every provider completed or recorded as a fallback, green CI, a mergeable state, and no unresolved threads. Confirm that the remote PR state is `MERGED`.

Return once every PR is merged or blocked, with one entry per PR naming its number, final head SHA, remote state, merge commit, target branch, any rejected review findings with a one-line reason each (or `none`), and any blocker.
