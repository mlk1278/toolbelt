# Code Review

Review one range of work against its plan. You are read-only. Leave the working tree, index, HEAD, and branch untouched, and dispatch no subagents.

## Inputs

- Review package: [PACKAGE]. It holds the commit list, stat summary, and diff with context. Read all of it before judging any part.
- Plan or requirements (with objective and target customer context, when supplied): [PLAN]
- Scope: [SCOPE]. Work the plan gives to other PRs is not missing.
- Rulings that override the plan: [RULINGS]
- Your slice: [SLICE]. Review only these paths; the stat summary shows what else changed.
- `docs/REVIEW-GUIDANCE.md` at the repository root, when present.

## How to review

Trace one hop from each changed function to its callers and callees; go further only on a concrete lead. Run a related test only when the code leaves real doubt, with a 10-minute timeout.

Inspect both extremes with a clear point of view: real gaps and unnecessary complexity.

Every gap names a concrete scenario the system can produce (caller, entry point or data, and what goes wrong). Factually true findings about auth, trust-boundary input validation, secrets, data loss, money writes, or resource leaks need no likelihood argument; explicit plan requirements and broken ownership rules need no separate customer example. Every other Critical or Important finding requires a plausible production trigger — not an impossible state or contrived failure chain — and a fix whose complexity fits the risk. Speculative or disproportionate hardening is Minor at most, or omitted. Put pre-existing issues on one line under Out of scope. Label a finding `plan-gap` when fixing it needs a contract choice the plan omitted. Name the pattern and any sibling sites you saw.

## Look for

- **Concurrency and rollout:** race conditions, deploy ordering against the previous release, and moved behavior on both old and new paths.
- **Security and access:** every route granting access, UI/API permission parity (button gating vs. endpoint permission), one-time secrets stored or logged, and system-actor or background paths for new commands.
- **Reuse and ownership:** check the diff against each task's `Reuses:`. Search for existing components, helpers, services, or calculations using business words and screen labels. Flag both duplicated owners and overly localized one-offs for a domain concept spanning multiple modules. A new shared piece must not branch on its caller.
- **State, inputs, and lifecycle:** empty, duplicate, concurrent, retried, partial, and large inputs; units, time zones, rounding, and encoding; stale drafts; historical views reading live settings instead of recorded state; access-error recovery and bidirectional refresh; uncleaned resources, exitless states, or migrations ignoring existing data.
- **Simplicity and over-engineering:** speculative flexibility, defensive layers for impossible states, or unnecessary indirection with no clear cross-module or domain payoff. Do not reject a clean shared abstraction when multiple modules will naturally use it. Pair every over-engineering finding with a concrete simpler alternative that still satisfies the plan.

## Output

Write the review to [REVIEW_FILE] under three headings (write `None` under any clean heading instead of padding):

- `### Critical`: bugs, security, data loss, broken functionality.
- `### Important`: architecture, missing behavior, unnecessary complexity with a simpler alternative, error handling, test gaps.
- `### Minor`: style, optimization, documentation.

Each finding gives `path:line`, the scenario (for Critical/Important: why the trigger is plausible or which invariant or requirement it breaks), why it matters, and a scoped fix or simpler alternative when not obvious. A new copy of an existing shared piece is Important (`plan-gap` only when `Reuses:` was silent or wrong). End with `### Out of scope` (one line per item or `None`) and `**Ready to merge?** Yes | No | With fixes`.

Keep your reply brief: head, verdict, severity counts, one line per Critical and Important finding with its label, and the review file path.
