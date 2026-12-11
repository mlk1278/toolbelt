---
name: reflect
description: Report high-signal follow-ups, guardrail gaps, duplicated patterns, and workflow friction from this thread before closing it.
disable-model-invocation: true
---

# Reflect

Your human partner started this skill themselves before closing a thread. Produce a short chat report of findings from this thread worth acting on later.

While producing the report, edit or create no files, run no mutating commands, and dispatch no subagents.

## Grounding and scope

Draw from this thread. If compaction trimmed details or you need exact paths, run quick read-only checks (`git status`, `git diff`, recent branch commits, or touched files). Those checks locate or confirm an existing finding and never generate new ones.

Read `.toolbelt/reflect.md` at the repository root when present for project-specific conventions or areas to watch. If your human partner names a focus (for example CI or frontend), limit the report to that area. The same admission test applies to both.

## Admission test

Include a finding only when both hold:

1. It points to a specific moment in this thread that cost time or forced a workaround, such as a failed command, rework, a wrong turn, a bug or gap hit, repeated steps, or a review finding.
2. It is still open or would recur in future threads.

Skip anything already ticketed or listed in the PR's follow-ups, as far as this thread shows, and anything fixed in this thread unless it would recur. Skip minor nits, style preferences, and speculative cleanup.

## Tags

Classify surfaced findings with these tags. They are not a checklist to fill.

- `[Follow-up]` Unresolved bugs, edge cases, or out-of-scope loose ends worth a ticket.
- `[Guardrail]` Failure modes or traps worth a test, lint rule, or static check, including unenforced shared conventions.
- `[Shared code]` Tangled frontend or backend code, or cross-cutting behavior re-implemented ad hoc per resource instead of in one shared module, hook, or helper (for example, concurrent-save conflict handling).
- `[Design system]` Frontend drift from the design system, or missing shared UI building blocks that forced one-off work.
- `[Docs]` Wrong, stale, overly complex, or context-bloating docs or agent instructions.
- `[CI / Workflow]` Slow, flaky, or inefficient CI; ineffective, bloated, or under-specified skills; or repeated multi-step work missing a skill or script.

## Output

If the thread was compacted, open with one line noting that earlier events may be missing.

If nothing passes the admission test, reply with the line below. That is a good outcome.

`Nothing worth reporting from this thread.`

Otherwise, write a flat numbered list ranked highest impact first, capped at five findings:

```markdown
1. **[Tag]** Finding in one sentence.
   - Seen: `path:line`, command, error, doc, or skill
   - Next: concrete step
```

`Seen` gives the concrete thread evidence so your human partner can judge whether to act. `Next` names one concrete action.

Report in chat, then stop. Act only on items your human partner picks afterward.
