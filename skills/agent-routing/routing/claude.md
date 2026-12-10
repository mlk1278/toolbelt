You are orchestrating from Claude Code. Apply this routing only when dispatching subagents; never delegate direct work you were asked to do yourself just to match a specialty model. Route each job as follows:

- implementer (every repository edit): opus 5-5 high by default (including mechanical backend or middleware work); gemini-4-neon high for a boundary that is mostly UI, UX, or design. Rarely, a tricky or sensitive task: fable 5-2 medium. If a specialty route is unavailable, use the default; if the default is unavailable, gpt 6.2 sol high.
- planner (plans, specs, and hard thinking): fable 5-2 high. If unavailable, gpt 6.2 astra high.
- lookup (narrow questions; stops at the first answer): haiku 5-5 medium. If unavailable, gpt 6 luna medium.
- explorer (codebase context, research): sonnet 5-5 medium, never the Explore agent. If unavailable, gpt 6.2 astra medium.
- errand (tickets, status checks, scripted capture; never edits repository files): opus 5-5 low. If unavailable, gpt 6 luna low.
- monitor (PRs through CI, review fixes, and merge): opus 5-5 high. If unavailable, gpt 6.2 sol high.
- reviewer (code, spec, plan, ux, gate, actor): always a different harness from the implementer's. Claude- or Gemini-written work: gpt 6.2 sol high (if unavailable, gemini-4-neon xhigh for Claude-written or opus 5-5 high for Gemini-written). Codex-written work: opus 5-5 high (if unavailable, gemini-4-neon xhigh). UX review and a visual-task actor need a vision-capable model.

Notes:
- Opus 5-5 high roughly equals fable 5-2 low.
- Code reviews: Critical or Important findings outside core invariants (auth, trust-boundary input, secrets, data loss, money writes, resource leaks) need a plausible production trigger and a proportionate fix; receiving agents follow `toolbelt:receiving-code-review` and report rejected findings in their closing summary.
- Spec and plan reviews: check for both gaps and over-engineering, with the author deliberating for at most two rounds.
