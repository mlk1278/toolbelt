---
name: receiving-code-review
description: Use when acting on code review feedback from a person or an external reviewer, before implementing it.
---

# Receiving Code Review

Implement your human partner's feedback once understood. Ask any clarifying questions together.

## Judge each model or provider finding before editing

Verify the claim against the code regardless of severity. Check callers before declaring code unused. Rebut false claims with evidence.

- **Requirements.** Fix unmet specifications, ownership violations and security defects. Protect authorization, tenant isolation and secrets against deliberate misuse at any scale. Evaluate extra hardening separately.
- **Tests and simplicity.** Cover untested requirements or material risks. Accept concrete behavior-preserving simplifications.
- **Likelihood and impact.** For other defects, trace the trigger under intended use, including new capabilities without callers. Act when either likelihood or impact reaches medium. For races, identify how often the actors overlap on the same record and what harm remains after automatic recovery. Disregard rare, low-impact defects even when cheap, like an occasional repair colliding with a worker and regenerating one preview. Fix even rare races that can double-charge customers or silently overwrite their work. Fix routine web friction like losing focus after every save. Check ordinary keyboard, touch and pointer use even if screenshots pass.
- **Remedy.** Choose the smallest change and test that cover the real harm across supported workflows. Weigh maintenance, regression risk and affected callers separately from the finding. Explain why a local fix falls short before widening a shared contract. Keep shared primitives planned for multiple modules.

Search for siblings of accepted defects. Fix in-scope matches together and name them or the search run. List remaining sites with reasons. Summarize significant rejections.

Outside delivery, one optional follow-up can resolve a close call. Resume the reviewer or dispatch fresh for heavily reworked code. Take unresolved design, scope or prior-decision conflicts to your human partner with options and a recommendation. Unattended, prefer the simpler approach unless it violates an invariant. Record the disagreement.

## Replying on GitHub

Reply in the review comment's thread.

```
gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies -f body='...'
```
