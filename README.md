# Toolbelt

A software development methodology for coding agents, built from composable skills plus a bootstrap that makes sure the agent actually uses them.

Short skills written for current models, three harnesses, and a delivery pipeline that carries work from an idea through a merged PR. It installs globally and assumes nothing about the project it lands in.

## How it works

It starts the moment you fire up your coding agent. As soon as it sees you're building something, it *doesn't* jump into writing code — it steps back and asks what you're actually trying to do.

Once the conversation has produced a design you've approved, it writes that into a spec, gates the spec with you and a reviewer from a different model family, then turns it into an implementation plan detailed enough that a subagent with no project context can execute it.

Then it runs the plan: implementers carry each pull-request-sized slice, risky tasks get their own review, and one independent review gates the whole slice before it becomes a pull request. It's not unusual for this to run autonomously for a couple of hours without drifting from the plan.

The skills trigger themselves, so there's nothing to remember.

## Installation

Install once per harness; the plugin is global and every project picks it up.

### Claude Code

```bash
/plugin marketplace add mlk1278/toolbelt
/plugin install toolbelt@toolbelt-dev
```

Start a fresh session afterward — the session-start hook registers on load.

### Codex

```bash
/plugins
```

Search for `toolbelt` and select `Install Plugin`. Subagent dispatch needs multi-agent support, so make sure `~/.codex/config.toml` has:

```toml
[features]
multi_agent = true
```

Codex does not run hooks shipped inside plugins, so project agent routing needs one more step. From a clone of this repository, run `scripts/setup-codex-routing` once per machine, then trust the new SessionStart hook when Codex next starts. Without it, Codex sessions use the bundled routing defaults.

### Antigravity

```bash
agy plugin install https://github.com/mlk1278/toolbelt
```

That makes a copy, so repeat it after each release. To always run the current version instead, keep a checkout on `main` and list its path in `~/.gemini/config/plugins.json`:

```json
{ "entries": [{ "path": "/path/to/toolbelt" }] }
```

Use one or the other. Remove an installed copy with `agy plugin uninstall toolbelt`. Anywhere with its own `~/.gemini`, such as a container, needs its own `plugins.json` and the checkout at the same path.

Antigravity reads `.antigravity-plugin/plugin.json` and runs the root `hooks.json` `SessionStart` hooks natively (`using-toolbelt` bootstrap plus `.toolbelt/routing/antigravity.md` routing injection), with no separate setup step. Start a fresh session afterward.

## Per-project configuration

Nothing is required. Each is optional and read only when present:

| File | Purpose |
|---|---|
| `.toolbelt/routing/<harness>.md` | Plain-English agent routing per orchestrating harness (`claude.md`, `codex.md`, `antigravity.md`), read from the main checkout |
| `.toolbelt/pr-policy.md` | Which review providers to await, complexity lanes, timeouts |
| `.toolbelt/worktree-policy.md` | Port ranges, sidecar containers, and per-worktree resources so parallel worktrees don't collide |
| `.toolbelt/ux-capture.json` | How `ux-review`'s capture tool starts the app, signs in, styles captures, and which writes and setup calls it allows |
| `.toolbelt/reflect.md` | Project-specific conventions or areas for `reflect` to watch |
| `docs/REVIEW-GUIDANCE.md` | Project review conventions; implementers follow them and reviewers check against them |
| `AGENTS.md` | Entry-point summary — copy from [docs/AGENTS-SNIPPET.md](docs/AGENTS-SNIPPET.md) |

Scratch lands in `.toolbelt/`; add it to `.gitignore`. See [docs/ADOPTING-IN-A-PROJECT.md](docs/ADOPTING-IN-A-PROJECT.md) for the adoption checklist and how to verify a project resolves its routes.

## The Basic Workflow

1. **brainstorming** - Activates before writing code. Refines rough ideas through questions, explores alternatives, presents the design in sections for approval.

2. **writing-specs** - Activates with an approved design, or directly when you ask for a spec. Writes and commits the spec, then gates it with your review and a review from a different harness.

3. **writing-plans** - Activates with an approved spec. Splits the work into PR boundaries, each with a risk level, and tasks that state their files, contract, what proves them, and a verify command; the implementer writes the code. Reviewed on a different harness, then waits for your approval.

4. **delivery** - Activates with an approved plan. Per PR boundary: creates a worktree, dispatches one implementer for all of the boundary's tasks, runs one independent review unless `Risk` is `none`, then hands the branch to a pr-monitor that owns CI, review, fixes, and merge.

5. **finishing-a-development-branch** - Run by the pr-monitor, or directly when you finish work by hand. Verifies tests, then merges, opens a PR, keeps, or discards the branch.

**quick-task** covers small, already-decided changes: a mini-plan with one task per fix, straight into delivery as one PR.

**The agent checks for relevant skills before any task.** Mandatory workflows, not suggestions.

## What's Inside

### Skills Library

**Testing**
- **test-driven-development** - RED-GREEN-REFACTOR cycle (includes testing anti-patterns reference)

**TypeScript**
- **typescript-best-practices** - Rules that keep the compiler checking, for writing, editing, or critiquing `.ts` and `.tsx` files

**Debugging**
- **systematic-debugging** - 4-phase root cause process (includes root-cause tracing and condition-based waiting)
- **verification-before-completion** - Audit every claim against a tool result before reporting

**Collaboration** 
- **brainstorming** - Socratic design refinement
- **writing-specs** - Spec documents and their review gates
- **interactive-design** - Frontend-first prototyping against fixture-backed API contracts
- **hill-climb** - Improve an existing screen, workflow, or product outcome in measured attempts, from polishing one screen in one session to a multi-round campaign across many inputs
- **writing-plans** - Detailed implementation plans
- **middle-ground** - Review specs and plans for missing requirements, realistic risks and work the customer doesn't need yet
- **requesting-code-review** - Pre-review checklist
- **receiving-code-review** - Verify feedback against the code before acting on it
- **using-git-worktrees** - Parallel development branches
- **finishing-a-development-branch** - Merge/PR decision workflow

**Delivery**
- **quick-task** - Small decision-complete changes, straight to one merged PR
- **delivery** - An approved plan, one implementer and one reviewed PR per boundary, through merge
- **agent-routing** - Resolves logical roles to concrete agent routes
- **configure-routing** - Write a project's routing file from a plain-language description; you start it by name, agents never do
- **ux-review** - UX review for new flows, material UI changes, or requests to check screens
- **pr-monitor** - PR publication, CI, review providers, fix loops, and merge

**Meta**
- **writing-skills** - Create and edit skills and other agent-consumed documents (includes testing methodology)
- **unslop** - Cut AI tells from writing, leaving the exact formats agents rely on alone; you start it by name, agents never do
- **quorum** - Independent proposals from models you pick, folded into one proposal; you start it with `/quorum`, agents never do
- **reflect** - Report high-signal follow-ups, guardrail gaps, duplicated patterns, and workflow friction from this thread; you start it with `/reflect`, agents never do
- **using-toolbelt** - Introduction to the skills system

## Philosophy

- **Test-Driven Development** - Write tests first, always
- **Systematic over ad-hoc** - Process over guessing
- **Complexity reduction** - Simplicity as primary goal
- **Evidence over claims** - Verify before declaring success

## Working on this

See [CLAUDE.md](CLAUDE.md) for how skills are structured and what not to break, and `skills/writing-skills/SKILL.md` for the full guide to writing them.

`scripts/token-audit <session.jsonl>` reports where a session and its subagents spent their tokens; it reads Codex rollouts and Claude Code transcripts.

Plugin-infrastructure tests live in `tests/` and run via the relevant `run-*.sh`. Skill-behavior evals use an external drill harness cloned into `evals/`, which is gitignored and not included here.

## Credit

Toolbelt began as a fork of [Superpowers](https://github.com/obra/superpowers) by [Jesse Vincent](https://blog.fsck.com) and [Prime Radiant](https://primeradiant.com). The methodology and much of the original skill content came from there. It has since diverged and is maintained independently.

The editorial rules in `writing-skills` are adapted from [Matt Pocock's skills](https://github.com/mattpocock/skills) (MIT).

`unslop` is adapted from [Lauren Tan's skill in cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack/skills/unslop) (MIT).

`typescript-best-practices` is adapted from [Lauren Tan's skill in cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack/skills/typescript-best-practices) (MIT).

## License

MIT License - see LICENSE file for details
