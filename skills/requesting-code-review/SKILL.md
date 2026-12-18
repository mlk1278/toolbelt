---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

# Requesting Code Review

Get an independent review of finished work when working outside delivery, because delivery runs its own review. Give the reviewer only the context you build, never your session history.

1. **Pick the range.** BASE is the commit recorded before the work began, or `git merge-base origin/<default-branch> HEAD` (never `HEAD~1`). Use `git rev-parse HEAD` as HEAD.
2. **Build the package.** Run `bash ../delivery/scripts/review-package BASE HEAD`. The script prints the package path.
3. **Dispatch the reviewer.** Run `bash ../delivery/scripts/dispatch-prompt reviewer --package FILE --requirements "<plan or spec path, plus objective and target customer if absent>"`. Route a `reviewer` with specialty `code` through agent-routing on a harness other than the author's, and dispatch "Read <printed path> and follow it." Keep the reviewer's thread id for optional clarification.
4. **Act on the verdict.** Follow toolbelt:receiving-code-review on the review file: fix Critical and Important findings that hold up, note Minor ones, push back or run at most one optional follow-up on close calls, and summarize material fixes, significant rejections, and any unresolved trade-off.
