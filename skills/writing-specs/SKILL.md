---
name: writing-specs
description: "Use after brainstorming reaches an approved design, or when your human partner asks for a spec directly or hands you written requirements. Writes, reviews, and gates the spec document before planning starts."
---

# Writing Specs

<ENTRY-GATE>
You normally arrive from brainstorming with a design your human partner approved section by section. Arriving from interactive-design with a reconciled contract ledger is an equivalent entry. Direct entry is allowed when your human partner asks for a spec or supplies written requirements; skipping brainstorming is their call, never yours.
</ENTRY-GATE>

## 1. Gather context

On direct entry, have background subagents explore prior art, the affected code and screens, and relevant docs. Ask your human partner only what they alone know. When an open decision changes what gets built, ask one question per message. If several decisions are open, switch to the brainstorming skill instead.

Whether you entered directly or arrived from brainstorming, delegate searches for what the app already shows or does through agent-routing. Send a narrow question to `lookup` and tell it to stop at the first complete answer. Send a wide question to `explorer`. The first time you delegate, tell your human partner in one line which routes you are using and that they can name a different model. Do not wait for a reply.

## 2. Write the spec

Commit the spec to `docs/toolbelt/specs/YYYY-MM-DD-<topic>-design.md`, or to the path your human partner names. Cover architecture, components, data flow, error handling, and testing, each scaled to its own complexity.

- Put global constraints at the top verbatim, including version floors, dependency limits, naming and copy rules, and platform requirements. Every task inherits them.
- Split the design into units with one purpose and clear interfaces.
- Cut anything the design does not need. Fix existing problems only where they affect this work.
- Leave no placeholders such as "TBD", "add error handling", or "similar to the above". Any deferred decision only moves into the plan.

Every spec includes a **What already exists** section. For each piece of information the feature shows and each calculation or decision it makes, state where the app already handles it. Name the screen or the shared piece that owns it, or note that none exists. When the same thing will appear in more than one place, state whether it will be shared from the start, what must stay identical everywhere, and what each place may do differently. Name screens and concepts here, not files; file paths and symbols belong in the plan.

<Good>
Line items already appear on the estimate and invoice screens through one shared line-items table, and line totals come from one shared money helper. The new visit summary shows line items too, so it uses the same table and adds a Visit column. It matches the invoice screen's column order and totals row.
The planner knows exactly what to search for and which screen to match.
</Good>

<Bad>
Follow existing patterns for the line items.
The planner still has to find out whether a shared table exists, and two planners would answer differently.
</Bad>

## 3. Review

Check the spec once for placeholders, contradictions, requirements open to two readings, and scope too large for one plan. Fix what you find inline.

Before presenting the spec to your human partner, route a `reviewer` with specialty `spec` through toolbelt:agent-routing on a different harness from yours. If none exists, stop and tell your human partner. Ask it to look for both:

- **Gaps and reuse:** missing requirements, ambiguity, places an implementer would have to guess, and pieces being rebuilt that already exist.
- **Over-engineering:** unnecessary complexity, premature abstractions, or parts that could be simpler, cleaner, and more maintainable while meeting the goal.

Deliberate for at most two rounds (the initial review is round one). Adopt changes that close real gaps or genuinely simplify the design, and push back with reasoning on suggestions that add unnecessary complexity, chase implausible edge cases, or conflict with the approved intent. If you pushed back or made substantive edits, send round two with the updated spec path, what you adopted, and why you rejected the rest. Settle small technical calls autonomously and commit the revised spec.

Present the spec to your human partner with brief review notes (reviewer harness, key simplifications adopted, rejected suggestions with one-line reasons, and any unresolved design trade-off that needs their call), then ask:

> "Spec written and committed to `<path>`. Please review it and let me know if you want to make any changes before we start writing out the implementation plan."

Wait for their response. Make any requested changes, and proceed only after they approve.

Then invoke the writing-plans skill. Do NOT invoke any other skill.
