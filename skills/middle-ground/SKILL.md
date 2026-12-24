---
name: middle-ground
description: Use when requesting, giving or receiving an independent review of a spec, implementation plan or proposed design before implementation.
---

# Middle Ground

Reviewers follow **Give the review** only. Authors with feedback start at **Decide what to change**.

## Request the review

Use `toolbelt:agent-routing` (required) to dispatch one independent `reviewer` on a different harness from the author's. Use specialty `plan` for implementation plans and `spec` for specs and proposed designs.

Send the document and supporting paths, the checks from the calling skill, and the **Give the review** instructions below. Summarize the objective, target customer's workflow, product stage, expected scale and settled decisions or exclusions from the project and conversation. State material unknowns instead of guessing.

## Give the review

Review read-only without dispatching subagents. Verify claims against the project and settled decisions. Respect exclusions unless they conflict with requirements or core invariants. Report both sections, writing `None` where clean.

- **Gaps.** Give the location and smallest adequate fix. Identify unmet requirements, ownership violations, broken invariants or decisions left to guesswork. Flag one-offs where several modules need the same behavior. For other risks, show a plausible trigger at expected scale, frequency, harm to customers and why acting now justifies the cost. Omit speculative growth, contrived cases and rare, low-impact failures.
- **Unnecessary complexity or scope.** Pair each unnecessary layer or premature feature with a simpler alternative that meets the goal. Preserve shared pieces with clear uses across modules.

Protect security, tenant isolation, financial correctness and data integrity even at small scale. A rare retry that can double-charge a customer matters.

## Decide what to change

Before editing, independently verify each claim against the project and settled decisions. Even if true, why does this customer need a change now? Weigh likelihood and impact against complexity, regression risk and maintenance. Disregard rare, low-impact issues even when cheap to fix. Defer work justified only by future scale.

Judge the remedy separately. Preserve requirements, ownership and core invariants. Accept useful simplifications. If two people can silently overwrite each other's edits, fix the lost update. An existing version check may cover it without a new locking service.

Settle clear calls yourself. Allow one follow-up if it could change the decision. Resume the reviewer for clarification. After substantial revisions, send a fresh reviewer the original brief, revised document, prior findings and your decisions with reasons.

Return brief notes with the reviewer harness, material changes, significant rejections or deferrals and their reasons. Bring unresolved trade-offs to your human partner with both sides and your recommendation. Unattended, prefer the simpler option consistent with invariants and settled decisions and record the trade-off.
