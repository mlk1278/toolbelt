# Adopting Toolbelt in a Project

The plugin is global. There is nothing to install per project, and a project with no configuration at all works with the bundled defaults. Everything below is optional and read only when present.

## Optional per-project files

| File | Purpose |
|---|---|
| `.toolbelt/routing/claude.md`, `.toolbelt/routing/codex.md`, `.toolbelt/routing/antigravity.md` | Plain-English agent routing for sessions orchestrated from that harness. Read from the main checkout, so one edit reaches every worktree. Bundled defaults live in `skills/agent-routing/routing/`. Codex needs `scripts/setup-codex-routing` once per machine. |
| `.toolbelt/pr-policy.md` | Which review providers to await, complexity lanes, and timeouts. May name the project's own PR-state command in place of `pr-state`, and may forbid moving low-severity findings to a `## Follow-ups` list. |
| `.toolbelt/worktree-policy.md` | Port ranges and how to claim a non-conflicting set, sidecar containers and their naming, per-worktree data directories, teardown at finish, and the limit on concurrent implementers, which defaults to three. Read by `using-git-worktrees` before it creates anything. |
| `.toolbelt/ux-policy.md` | How this app is captured and reviewed by `ux-review`, where the author's final capture goes to one routed reviewer per changed piece and anyone can ask for screens to be checked. Every section is optional. **Capture command and finished-capture check:** the commands authors run. **Launch, Auth, Theme, Data:** how to serve, sign in, switch themes, and seed data. **Viewports and themes:** the supported set. **Allowed exceptions:** allowed overflow or overlap selectors. **Design reference:** the design-system doc and catalog route; the reviewer reads the doc and runs nothing. **Reference screens:** unchanged screens to match. **Harness notes:** capture gotchas learned in this project. |
| `.toolbelt/ux-capture.json` | Settings shared by every `ux-review` capture: how to start the app and reuse a running one, how to sign in through the app's dev login, or with form steps only when it has none, and where the session is kept, capture-only CSS, extra request-guard allowances, the API base and headers for setup calls, and the setup block list. See `skills/ux-review/matrix.md` for fields. Commit it with a `.gitignore` exception, keeping secrets in `{{env.NAME}}`. |
| `.toolbelt/reflect.md` | Project-specific conventions or areas for `reflect` to watch, read from the current repository root. Findings still need evidence from the thread; the file does not make `reflect` audit the repo. Commit it with a `.gitignore` exception if worktrees should see it. |
| `docs/REVIEW-GUIDANCE.md` | Review conventions for this codebase, handed to reviewer subagents. |
| `AGENTS.md` | Entry-point summary. Copy from [AGENTS-SNIPPET.md](AGENTS-SNIPPET.md). |

`.toolbelt/` is also where scratch lands, including `sdd/`, `quick/`, and `brainstorm/`. Add it to `.gitignore`, because the contents are regenerated.

## Checking what a session will see

```bash
<toolbelt-checkout>/hooks/load-routing claude
```

Prints the `<AGENT-ROUTING>` block a session in the current directory receives, or nothing when the project has no routing file for that harness, in which case the bundled default applies.

## Verifying the install in a project

Start a clean session and send exactly:

> Let's make a react todo list

`brainstorming` must auto-trigger before any code is written. If it doesn't, the session-start bootstrap isn't loading and nothing else is worth debugging yet. The hook registers on session load, so a mid-session install won't take effect until you restart.

## Migrating a project that used the pre-rename names

Skills were once prefixed. If a project's `AGENTS.md`, `CLAUDE.md`, or docs still reference the old names, replace them using the old name on the left:

| Old | New |
|---|---|
| `superpowers:` | `toolbelt:` |
| `superpowers:using-superpowers` | `toolbelt:using-toolbelt` |
| `workstack-delivery` | `delivery` |
| `workstack-quick-task` | `quick-task` |
| `workstack-agent-routing` | `agent-routing` |
| `workstack-pr-monitor` | `pr-monitor` |
| `workstack-ux-gate` | `ux-review` |

Config and scratch moved under one dot-dir: `.workstack/` and `.superpowers/` are now `.toolbelt/`. Agent routing now lives in `.toolbelt/routing/<harness>.md`; the old `agents.json` is no longer read. Name the `errand` role, formerly `operator`, and the reviewer specialties `code`, `spec`, `plan`, `ux`, `gate`, and `actor` there.
