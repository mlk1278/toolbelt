You are orchestrating from Codex. Apply this routing only when dispatching subagents; never delegate direct work you were asked to do yourself just to match a specialty model. Route each job as follows:

- implementer (every repository edit): gpt 6.2 sol high by default; opus 5-5 high for a boundary that is mostly mechanical backend or middleware, and gemini-4-neon high for one that is mostly UI, UX, or design. If a specialty route is unavailable, use the default; if the default is unavailable, opus 5-5 high.
- planner (plans, specs, and hard thinking): gpt 6.2 sol high. If unavailable, fable 5-2 high.
- lookup (narrow questions; stops at the first answer): gpt 6 luna medium. If unavailable, haiku 5-5 medium.
- explorer (codebase context, research): gpt 6.2 astra medium. If unavailable, sonnet 5-5 medium.
- errand (tickets, status checks, scripted capture; never edits repository files): gpt 6 luna low. If unavailable, opus 5-5 low.
- monitor (PRs through CI, review fixes, and merge): opus 5-5 high. If unavailable, gpt 6.2 sol high.
- reviewer (code, spec, plan, ux, gate, actor): always a different harness from the implementer's. Codex-written work: opus 5-5 high (if unavailable, gemini-4-neon xhigh). Claude- or Gemini-written work: gpt 6.2 sol high (if unavailable, opus 5-5 high for Gemini-written or gemini-4-neon xhigh for Claude-written). UX review and a visual-task actor need a vision-capable model.

Notes:
- Code reviews: Critical or Important findings outside core invariants (auth, trust-boundary input, secrets, data loss, money writes, resource leaks) need a plausible production trigger and a proportionate fix; receiving agents follow `toolbelt:receiving-code-review` and report rejected findings in their closing summary.
- Spec and plan reviews: check for both gaps and over-engineering, with the author deliberating for at most two rounds.
