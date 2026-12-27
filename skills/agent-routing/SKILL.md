---
name: agent-routing
description: Use before any dispatch that needs a role resolved. Callers request logical roles and never pick concrete agents themselves.
---

# Agent Routing

Follow the project's routing doc as written — model, effort, and dispatch instructions — without overriding or escalating it.

## Precedence

1. Your human partner's direct instruction.
2. The `<AGENT-ROUTING source="...">` block injected from `.toolbelt/routing/<harness>.md` in the project's main checkout.
3. When that block is absent, the bundled `routing/claude.md`, `routing/codex.md`, or `routing/antigravity.md` next to this file.

Apply routing only when dispatching subagents; never delegate direct work you were asked to do yourself. If a required route is missing or unavailable, stop and tell your human partner instead of substituting another model.

## Roles

| Role | Owns |
|---|---|
| `implementer` | Every repository edit. |
| `planner` | All planning work. |
| `lookup` | Narrow codebase or web questions; stops at the first complete answer. Falls back to `explorer` if unnamed. |
| `explorer` | Read-only mapping of a system, competing implementations, or affected callers. |
| `errand` | Tickets, status checks, scripted capture. Never edits repository files. |
| `monitor` | PRs through CI, review providers, review fixes, and merge. |
| `reviewer` | Review, with specialty `code`, `spec`, `plan`, `ux`, `gate`, or `actor`. |

Keep reviewers on a different harness from the implementer unless the routing doc or your human partner says otherwise.

## Waiting on background agents

When waiting on background agents, arm the stall watchdog against their transcripts:

```bash
bash scripts/stall-watch --minutes 45 <agent id or transcript>... --minutes 120 <monitor id or transcript>...
```

Re-arm it for remaining agents after it fires or an agent finishes. On a `STALLED` line, inspect the transcript tail; if a tool call hung, stop the agent and dispatch a replacement.
