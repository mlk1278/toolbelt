---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code
---

# Writing Plans

Write an implementation plan that one implementer per PR can follow from start to finish. The implementer reads the codebase, the plan's shared sections, and their own tasks, without reading the spec or this conversation. You decide contracts, risks, and scope; the implementer writes the code.

Save the plan to `docs/toolbelt/plans/YYYY-MM-DD-<feature-name>.md`, or to the path your human partner names. If the spec covers independent subsystems, propose one plan for each. Plan all the work before delivery starts so delivery can run unattended.

## Explore first

Read the nearest project instructions, the files you expect to change, and their tests. For each thing the work will show, calculate, save, or send, check whether the app already does it. Look for a shared component that displays the same information on another screen, a service or helper that already decides or calculates it, and middleware already on the request path. Search by the words the business uses, the labels on the screen, and the calculation itself, not only by your planned name for the new thing.

Delegate searches through agent-routing whenever the answer is not in a file you already know. Send narrow questions to `lookup`. Send wide questions to `explorer` when you need to map a system, find competing implementations, or list affected callers. Keep searching as questions come up while you write; exploration is not a single upfront step.

A `lookup` brief asks for a path, a symbol, and one line explaining what it does, and ends with "Stop as soon as you have found the answer." An `explorer` brief ends with "What would a competent implementer, working only from a written plan, get wrong here?"

The first time you delegate, tell your human partner in one line which routes you use and that they can name a different model. Do not wait for a reply.

Stop exploring once you can fill in every task's `Reuses:` without guessing.

## Shape

- Each PR boundary is one reviewable outcome whose verification passes without later boundaries. Every task belongs to one boundary.
- Aim for three to nine tasks and 1,000–4,000 changed lines (explain why above 3,000). A non-tiny one-task PR is fine; merge boundaries under ~100 lines into a neighbor unless they need separate release order, `Risk`, or revert.
- Independent boundaries touch disjoint files; a dependent boundary names one predecessor in `Depends on`. For a small shared file, assign its edit to one PR and verify the other passes without it; if both need it, record the dependency.
- Defer UI with no entry point yet to the PR that wires it up, keeping groundwork backend-only. Whenever a boundary builds UI, state how implementer and UX reviewer reach and inspect it; never build UI in a void.
- Set `Risk` to `high` (money, security, tenancy, migrations, shared contracts), `none` (sweeps, codemods, CI config — skips local review), or `medium` otherwise.

## Detail

- Write contracts: names, shapes, signatures, error codes, states, owners, and exact values.
- Write no SQL, code bodies, or tutorials.
- Reference code by path and symbol. File lists are hints.

Record the decisions the implementer cannot make alone. If a plan is longer than the code it describes, it contains code bodies; replace them with contracts.

<Good>
`POST /invoices/:id/void` requires the `invoice.void` permission. With it, the invoice's status becomes `voided` and the response is the updated invoice. A caller without it gets 403 `INVOICE_VOID_FORBIDDEN` and the invoice stays unchanged. A voided invoice cannot be voided again: 409 `INVOICE_ALREADY_VOIDED`.
The implementer knows every outcome a test must check and still chooses how to write the handler.
</Good>

<Bad>
```ts
const invoice = await db.invoice.findFirst({ where: { id } });
if (!can(actor, "invoice.void")) throw new ForbiddenError();
await db.invoice.update({ where: { id }, data: { status: "voided" } });
```
The body is longer than the decision it carries, and it still leaves out the error codes and the already-voided case. The implementer copies it instead of deciding, even when the code around it has changed since the plan was written.
</Bad>

## Shared pieces

When nothing exists yet but information will appear on more than one screen, plan it as a shared piece and name the other screens in `Reuses:`. If you expect more screens but cannot name them yet, say so; your human partner decides at plan approval.

A shared piece owns what must look and behave the same. Share what a fact means and how the app calculates or words it. Let each screen arrange those facts for the question it answers, such as a list row versus a confirmation dialog, and share a layout where it fits both. Each screen passes in what differs as data, columns, or callbacks. The shared piece never checks which screen or record type called it. Put business rules in the screen's own save path or in the backend.

You may propose a new shared component, helper, or service when it makes the app look, perform, or hold up better. Say what it improves and how a reviewer would see it.

Plan moving existing screens onto a new shared piece in the same plan, splitting the move into PRs by the normal size rule. Only your human partner may defer the move at plan approval. Never defer it silently as a follow-up.

<Good>
`**Reuses:**` `LineItemsTable` in `src/components/line-items-table.tsx`, which owns the row layout, quantity and price columns, and totals row. This screen passes in its own rows and an `onChange` callback. Match the invoice screen: same column order, spacing, and totals. Line totals come from `lineTotal` in `src/lib/money.ts`.
The implementer knows exactly what to use, what to pass in, and which screen to match.
</Good>

<Bad>
`**Reuses:**` use existing components where possible.
The implementer now has to find the component and make the decision the plan should have made.
</Bad>

<Good>
The estimate screen passes its extra Frequency and Discount columns into the shared table, which lays them out like the other columns.
A new screen adds columns by passing them in, not by editing the shared table.
</Good>

<Bad>
The shared table takes a `kind` prop and branches on `kind === "estimate"` inside to add those columns.
Every new record type then edits the shared table.
</Bad>

## Task fields

- **Files:** the files expected to change.
- **Contract:** what the task makes true.
- **Reuses:** one of three things. Name existing code this task uses or extends instead of writing its own, giving its path, symbol, and a few words on what it does. Or name the shared piece this task creates and its callers in this plan. Or write `none — <why>`, naming the search that found nothing. For user-visible work, also name the screen to match, what has to look the same, what legitimately differs, and which side owns each difference.
- **Layout:** include this only on a task that creates or reshapes something the user sees. State who uses it and what they decide there, list the facts in order of importance, and say where the main action sits. Explain how it adapts in its narrowest container and on a phone, and list the states to capture. Name the approved mockup or prototype when one exists. A new screen with no close match needs one rendered first with its hardest data for your human partner to approve. A change inside an already-approved shape names the screen to match in `Reuses:` instead.
- **Interfaces:** include this only on a task whose output another task in the plan uses. Name what it consumes and produces, with shapes.
- **Proves:** one line per decided behavior, with guards marked `(guard)`.
- **Verify:** the command that proves the task.

When a task adds a member to an enum, union, status, event, or operation, paste the search you ran for every list of those members and its results. For a scripted rewrite, name its exclusions; its `Verify` command reruns the script and ends with `git diff --exit-code`.

## Sections

Put the plan's sections in this order: Goal, Architecture, Global Constraints, Known Gotchas, Data Model if the schema changes, Risks, PR Boundaries, and then the tasks. Because `../delivery/scripts/task-brief` copies Global Constraints, Known Gotchas, Data Model, and Risks into every brief, keep those headings exact.

`## Risks` answers four questions:

- Who else reads or writes what this work deletes, stops writing, or recalculates?
- What does the previous release still read?
- What other entry points reach each invariant, such as a public link, import, replay, restore, worker, or alternate actor, and which shared guard does each call?
- Which touched files does another workstream claim?

The PR Boundaries table uses these exact columns: `| PR | Outcome | Tasks | Depends on | Risk | Independent verification |`.

## Example task

```markdown
### Task 3: Only managers void invoices

**Files:** `src/invoices/void.ts`, `src/invoices/routes.ts`, `tests/invoices/void.test.ts`

**Contract:** `voidInvoice(actor, invoiceId)` calls `can(actor, "invoice.void")` from `src/auth/policy.ts` before any write. A denied call returns 403 `INVOICE_VOID_FORBIDDEN` and changes nothing. The bulk-void worker calls `voidInvoice` as the system actor, which holds the permission.

**Reuses:** `can` in `src/auth/policy.ts`, the permission check every route already uses, with the system actor it defines for background work.

**Proves:**
- (guard) A technician voiding an open invoice gets 403 `INVOICE_VOID_FORBIDDEN`, and the invoice stays open.
- A manager voiding an open invoice sets its status to `voided`.
- The bulk-void worker voids as the system actor.

**Verify:** `npm test -- tests/invoices/void.test.ts`
```

## Not this

- A code body.
- A line number.
- A step-by-step tutorial.
- A restated testing rule.
- A task that cannot be verified on its own.

## Review

1. Run `bash scripts/plan-check PLAN` and fix everything it reports.
2. Check the plan against the spec. Every requirement needs a task, and names must agree across tasks.
3. Route one `reviewer` with specialty `plan` through agent-routing on a harness other than yours, and give it the plan and spec paths. Ask it to check both:
   - **Gaps and accuracy:** spec coverage, product decisions left to the implementer, PR boundaries and `Risk`, `## Risks`, each `Reuses:`, every `none`, missing or vague `Layout:`, UI with no reachable entry point, artificial serial `Depends on` chains, and rebuilt existing code.
   - **Over-engineering:** unnecessary abstractions, overly complex task structures, premature PR splits, or simpler and more elegant ways to satisfy the same contract.
4. Deliberate for at most two rounds (the initial review is round one). Adopt real gap fixes and simplifications, and push back with reasoning on speculative, overly niche, or over-engineered additions. If you pushed back or reworked tasks, send round two with the updated plan, what changed, and why you rejected the rest. Rerun `bash scripts/plan-check PLAN` after any edit. Settle small technical calls autonomously; take any unresolved change of approach to your human partner.

## Handoff

Give your human partner the plan path, the reviewer's harness, and a short summary (including key simplifications adopted and any rejected suggestions with one-line reasons), then wait for approval unless your human partner or the session's instructions say to proceed without it. Once approved, invoke toolbelt:delivery with the plan path. Do NOT invoke any other skill.
