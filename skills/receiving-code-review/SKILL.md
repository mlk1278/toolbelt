---
name: receiving-code-review
description: Use when acting on code review feedback from a person or an external reviewer, before implementing it.
---

# Receiving Code Review

Feedback is a claim about the code. Verify each item against the codebase before you change anything.

- Ask about every unclear item at once, before changing anything.
- Trust your human partner's feedback, and implement it once you understand it.
- For any other reviewer (model reviewers, review providers, or bots), evaluate every finding regardless of its severity label before editing code:
  - **Factual fit (always required):** verify the claim is true in this codebase and the suggested fix preserves existing behavior and holds on every supported platform.
  - **Invariant classes:** factually true findings about auth, trust-boundary input validation, secrets, data loss, money writes, or resource leaks need no likelihood argument — fix them.
  - **Plausibility and proportionality (every other finding):** verify the trigger is plausible in production (not an input or state the system cannot produce or a contrived chain of unrelated failures) and the fix's complexity is proportionate to the risk.
  - **Autonomous rejection and reporting:** if a finding fails factual fit, plausibility, or proportionality, reject it without pausing, state the code evidence or proportionality rationale concisely, and list every rejected finding with a one-line reason in your closing summary. If a finding conflicts with a decision from your human partner, take it to them first.
- Search for callers before accepting a claim that something is unused.
- A finding about one site is a finding about the pattern. Search for the same defect elsewhere, then fix every match in the same push, or list each remaining match and why you left it. Name the fixed siblings in your reply, or name the search that found none.

## Replying on GitHub

Reply inside the review comment's thread, not as a top-level PR comment:

```
gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies -f body='...'
```
