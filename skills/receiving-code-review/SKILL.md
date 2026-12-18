---
name: receiving-code-review
description: Use when acting on code review feedback from a person or an external reviewer, before implementing it.
---

# Receiving Code Review

Read review feedback like a peer engineer, not a checklist of orders. Have a point of view and verify each claim against the codebase before editing.

- Ask about every unclear item at once, before changing anything.
- Trust your human partner's feedback, and implement it once understood.
- For model reviewers, review providers, or bots, evaluate every finding regardless of severity:
  - **Factual fit:** verify the claim holds in this codebase and the fix preserves behavior across supported platforms.
  - **Invariants and direct requirements:** factually true findings about auth, trust-boundary input validation, secrets, data loss, money writes, resource leaks, explicit requirements, broken ownership rules, or concrete behavior-preserving simplifications need no likelihood argument — fix them.
  - **Plausibility and proportionality:** other findings need a plausible production trigger and proportionate complexity. Do not inline a clean shared primitive planned for multiple modules because this diff has one caller.
  - **Pushback, follow-up, and escalation:** reject findings failing these checks autonomously with brief evidence, noting significant rejections in your summary. In standalone cross-model reviews (outside delivery), you may run one optional follow-up (`t3_thread_send` or session resume for a close call; fresh dispatch only for heavily reworked code) when it could change the call. Escalate genuine design or scope trade-offs (or conflicts with prior decisions) to your human partner with both sides and your recommendation; unattended, prefer the simpler implementation unless an invariant is at stake and note the disagreement.
- Search for callers before accepting a claim that something is unused.
- A finding about one site is a finding about the pattern. Search for sibling defects, fix every match in the same push (or note why any remain), and name fixed siblings or the search run.

## Replying on GitHub

Reply inside the review comment's thread, not as a top-level PR comment:

```
gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies -f body='...'
```
