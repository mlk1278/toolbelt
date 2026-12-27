# Toolbelt Release Notes

Toolbelt is a fork of [Superpowers](https://github.com/obra/superpowers). It diverged at upstream v6.1.1 (2026-07-02); every release up to and including that one is upstream's work, and those notes live at https://github.com/obra/superpowers.

## v10.23.0 (2026-12-27)

- **Lean `agent-routing` without silent overrides.** `agent-routing` now tells agents to follow the project's routing doc as written (model, effort, and dispatch instructions) without overriding or escalating it. Removed the automatic `Risk: high` effort bump (both from `agent-routing` and `delivery`), the hardcoded AGX/`claude -p` dispatch rule, the duplicated review-stance block, the outage ceremony, and setup boilerplate.
- **`Risk: none` still skips local review.** `delivery` continues to skip local code review on `Risk: none` boundaries; all other boundaries use the routed reviewer's configured effort.

## v10.22.0 (2026-12-26)

- **Projects own how their screens look.** Specs, plans, prototypes and reviews no longer name an existing screen to match, and a new screen no longer needs an approved mockup first. An approved mockup is still followed. Plans say who uses a screen and what matters most on it; the implementer designs the rest under the project's own rules.
- **Front-end process is unchanged.** Agents still look for shared pieces, list the screens they plan to change, inspect their own captures and get an independent UX review. Reviewers now receive the project's instructions file and any approved mockup.
- **Antigravity.** The README explains how to run Toolbelt from a live checkout through `plugins.json`, so it no longer falls behind releases.

## v10.21.0 (2026-12-24)

- **Middle Ground.** Spec and plan reviewers now explain which requirements are missing or how a risk could affect the target customer at the expected scale. They also suggest simpler ways to meet the goal.
- **Review decisions.** Authors independently weigh each finding against the cost of fixing it. They can accept a problem, choose a simpler remedy and explain why they deferred or rejected other suggestions.

## v10.20.1 (2026-12-23)

Agents can ask multiple clarifying questions in one message during brainstorming, spec writing, and `/quorum`.

## v10.20.0 (2026-12-19)

- **Code review.** Reviewers and recipients independently assess likelihood and impact. They skip rare, low-impact defects and address costly races, security defects, unmet requirements and recurring problems in everyday use.
- **Web and UX review.** Code reviewers trace keyboard, touch, focus and state changes that screenshots can miss. UX reviewers flag recurring friction. Optional polish alone no longer starts a fix pass.
- **Delivery.** The new `dispatch-prompt fix` command gives the original or replacement implementer the review files, assignment, rulings and review criteria. Delivery checks scope expansion alongside rejected Critical findings.

## v10.19.0 (2026-12-18)

Simplifies Toolbelt's review workflow layers and applies balanced middle-ground review guidance across code, spec, and plan reviews.

- **Removed `smell-baseline.md` and de-duplicated review rules.** Dropped the mandatory Fowler smell catalog (`requesting-code-review/smell-baseline.md` and `[SMELLS_FILE]` in `code-reviewer.md` and `delivery/scripts/dispatch-prompt`), removed duplicated review-stance copy-paste from `agent-routing/routing/{antigravity,claude,codex}.md`, consolidated shared spec/plan deliberation rules into `agent-routing/SKILL.md`, and trimmed duplicated `receiving-code-review` restatements in `delivery/implementer-prompt.md` and `pr-monitor/SKILL.md`.
- **Balanced reuse vs. over-engineering (`code-reviewer.md`, `receiving-code-review`, `writing-specs`, `writing-plans`).** Replaced blanket anti-abstraction rules with explicit support for clean shared primitives planned for multiple modules while flagging overly localized multi-module one-offs as reuse gaps. Required over-engineering findings to propose a concrete simpler alternative, aligned sender/receiver exceptions (invariants, explicit requirements, ownership rules, and behavior-preserving simplifications), and allowed `None` under clean headings instead of padding.
- **Peer-to-peer receiving, optional follow-up, and clear escalation.** Framed `receiving-code-review` and spec/plan deliberation as peer-to-peer engineering judgment, made follow-up optional (at most one follow-up round / two total; thread resume to clarify vs. fresh dispatch for heavily reworked artifacts; restricted to standalone reviews outside `delivery`), clarified user-in-the-loop vs. unattended tie-breaking, and replaced hardcoded `origin/main` in `requesting-code-review/SKILL.md`.

## v10.18.0 (2026-12-10)

Adds the user-only `/reflect` skill for high-signal thread retrospectives before closing a thread.

- **New user-only `reflect` skill (`skills/reflect/SKILL.md`, `skills/reflect/agents/openai.yaml`).** Invoked explicitly by your human partner (`disable-model-invocation: true`, Codex `allow_implicit_invocation: false`) across Claude Code, Codex, and Antigravity. Produces a short, read-only chat report grounded in events from the current thread (up to five numbered findings across `[Follow-up]`, `[Guardrail]`, `[Shared code]`, `[Design system]`, `[Docs]`, and `[CI / Workflow]`), or replies `Nothing worth reporting from this thread.` when nothing clears the admission test.
- **Optional per-project guidance (`.toolbelt/reflect.md`).** Read from the repository root when present for project-specific conventions or areas to watch under the same thread-evidence admission test, documented in `README.md`, `CLAUDE.md`, and `docs/ADOPTING-IN-A-PROJECT.md`.
- **Test coverage.** Added `reflect` to the `user_only_skills` check in `tests/toolbelt/test-doctrine.sh` and added its word-count ceiling in `tests/toolbelt/test-word-counts.sh`.

## v10.17.0 (2026-12-09)

Calibrated code reviews against over-engineering on both ends, added two-round spec and plan deliberation, and updated bundled harness routing defaults.

- **Proportionality bar on code reviewers.** `requesting-code-review/code-reviewer.md` now separates core invariants (auth, trust-boundary input validation, secrets, data loss, money writes, resource leaks — which still require factual accuracy) from every other Critical or Important finding, which requires a plausible production trigger and a proportionate fix. Over-engineering is added to `## Look for`.
- **Autonomous pushback and end-of-run reporting on the receiving end.** `receiving-code-review`, `requesting-code-review`, `delivery` (`SKILL.md` and `implementer-prompt.md`), and `pr-monitor` let agents reject factually wrong, implausible, or over-engineered code-review findings autonomously without pausing (with the orchestrator diff-checking rejected Critical findings in `delivery`, and `pr-monitor` resolving implausible threads that touch no data, security, money, or confirmed step 5 bugs). Rejected findings are logged in the ledger and listed in closing summaries; `ux-review` is unchanged.
- **Spec and plan deliberation.** `writing-specs` moves cross-harness review before human-partner approval, and both `writing-specs` and `writing-plans` brief reviewers to check for both gaps and over-engineering with up to two rounds of author-reviewer deliberation and brief review notes in the summary.
- **Updated bundled routing and review stance.** `agent-routing` and `routing/{antigravity,claude,codex}.md` state that routing applies only when dispatching subagents (never delegating direct work off the current harness), default each harness to its own native models with observable specialty triggers (`opus 5-5 high` for mechanical backend/middleware boundaries, `gemini-4-neon high` for UI/UX/design boundaries), route `monitor` to `opus 5-5 high` across all harnesses, route `reviewer` to `gpt 6.2 sol high` (`opus 5-5 high` for Codex-written work), and carry the review stance for ad-hoc dispatches.

## v10.16.1 (2026-12-01)

Tightens planning, UX review, delivery ordering, and PR monitoring based on multi-PR delivery friction.

- **Defer unwired UI and prevent blind UI builds (`writing-plans`).** Plans defer UI with no entry point yet to the PR that wires it up, state how implementers and UX reviewers reach and inspect any UI a boundary builds, and resolve small shared-file edits by assigning them to one PR rather than artificially serializing independent work.
- **Group UX reviews and curb nitpick loops (`ux-review`, `reviewer-prompt`).** Related changed pieces on the same page or flow go to one UX reviewer (typically one or two per PR rather than one per card or dialog), and `blocker`/`should` are reserved for genuine user traps or criteria/design-reference breaks.
- **Publish small independent boundaries first (`delivery`).** Reduces mid-review rebases on larger shared-file boundaries.
- **Fix bugs in the PR's own new capability in place and cut sync/CI churn (`pr-monitor`).** Never rebut a confirmed bug in the PR's own new capability merely because no UI or caller exposes it yet (and exclude it from two-round deferral); avoid repeated mid-review syncs on open PRs; run project checks for the fix, affected callers, and startup tests when wiring changes before pushing fixes.

## v10.16.0 (2026-11-29)

Native Antigravity plugin support for Gemini models, without leaking Claude Code agent definitions into Antigravity installs.

- **Native Antigravity manifest and root `hooks.json`.** `.antigravity-plugin/plugin.json` declares the plugin natively (registered in `.version-bump.json`), and root `hooks.json` registers Antigravity `SessionStart` handlers for `using-toolbelt` and `.toolbelt/routing/antigravity.md`.
- **Claude Code agent definitions moved to `.claude-plugin/agents/`.** `.claude-plugin/plugin.json` now declares all 14 Claude agents explicitly, keeping root `agents/` absent so `agy plugin install` installs 0 agents instead of importing Claude model definitions.
- **Antigravity hook and transcript support.** `hooks/session-start` and `hooks/load-routing` detect Antigravity (`PLUGIN_ROOT` or `conversationId` on stdin), resolve workspace `cwd` / `workspacePaths[0]` instead of plugin `PWD`, and emit Antigravity's `injectSteps` `systemMessage` JSON (or `{}` when no routing file is present). `stall-watch` resolves Antigravity conversation transcripts under `ANTIGRAVITY_HOME`.
- **Antigravity tool reference and bundled Gemini routing.** Added `skills/using-toolbelt/references/antigravity-tools.md` and `skills/agent-routing/routing/antigravity.md` (`gemini-4-neon` and `gemini-4-hydrogen` with cross-harness Claude/Codex reviewers), and updated `using-toolbelt`, `agent-routing`, and `configure-routing`.

## v10.15.1 (2026-11-28)

A stall-watch fix, plus the delivery changes made since 10.15.0.

- **`stall-watch` times a symlinked transcript by its target.** A Claude Code background task's `.output` path is a symlink to the agent's transcript. The script read the link's own modified time, which never changes, so a busy agent watched through that path was reported STALLED.
- **The implementer's `DONE` reply carries a self-check line.** It names which **Look for** and project review-guidance checks applied and how each was verified, and delivery sends back a reply without it.
- **Implementers receive the project's review guidance.** `dispatch-prompt` adds the path of `docs/REVIEW-GUIDANCE.md` to the project rules when the file exists.
- **A full capture already taken at the final commit is reused** as the final capture when nothing has changed since.
- **The code reviewer looks for historical views or snapshots that read live settings** where they should read recorded state.

## v10.15.0 (2026-11-22)

The UX review skill is rewritten around one handoff and renamed from `ux-gate` to `ux-review`. The author of a change captures and checks its own screens, and a reviewer reads a small part of that capture.

- **The skill falls from about 1,200 words to about 630.** Preflight, coverage, capture, and matching-screen sections are gone, along with the separate gate runner agent and its second capture. The orchestrating session runs `ux-review` itself and never opens the images.
- **Reviews start two ways**, at a gate before final review or when someone asks for screens to be checked. The second needs no plan or branch and returns findings with no verdict.
- **The author's final capture is the evidence.** After committing, the implementer reruns the whole shot list and runs the finished-capture check when the project's UX policy names one. Its reply names each changed piece with its page, review shots, and task numbers, and lists other shots as author-checked. Delivery sends an incomplete reply back.
- **One reviewer runs per changed piece**, replacing one per changed page. A changed piece is what a user sees as one unit, such as a card, dialog, panel, table, or new page. The reviewer reads only its hardest-state shot and the whole-screen shot.
- **Smaller image sets found more defects.** On one screen with a blind judge and 11 known defects, one run each, the same reviewer found 6.5 from one shot plus the whole screen (7 images), 4.5 from four shots (18 images), and 4 from the whole capture (32 images). Telling it to finish each shot before opening the next still found 4.5.
- **Rebasing requires a new capture.** A branch rebased after its final capture gets another before the first review.
- **The reviewer prompt is unchanged.** A consuming project that named `ux-gate` in its own files should rename it to `ux-review`.
- **Word ceilings update in `tests/toolbelt/test-word-counts.sh`.** `ux-review/SKILL.md` is 630, and `delivery/implementer-prompt.md` is 1,001.

## v10.14.1 (2026-11-20)

The core workflow skills are rewritten in plain, readable prose with no behavior changes.

- **Core skills unslopped:** `delivery` (with `branch-lifecycle.md` and `implementer-prompt.md`), `requesting-code-review` (with `code-reviewer.md` and `smell-baseline.md`), `receiving-code-review`, `verification-before-completion`, `test-driven-development` (with `writing-good-tests.md`), `systematic-debugging`, `brainstorming` (with `visual-companion.md`), `interactive-design` (with `iteration-mode.md`), `writing-specs`, `writing-plans`, `quick-task`, `ux-gate` (with `matrix.md` and `reviewer-prompt.md`), `pr-monitor`, `finishing-a-development-branch`, `agent-routing`, `using-git-worktrees`, `using-toolbelt` (with `codex-tools.md`), `docs/WORKFLOW.md`, and `docs/ADOPTING-IN-A-PROJECT.md`.
- **Protocol kept intact:** every `<HARD-GATE>`, `<ENTRY-GATE>`, script-matched heading, placeholder token, status token, threshold, handoff line, and the tuned ordering in `skills/ux-gate/reviewer-prompt.md` stays unchanged. Opus 5.5 on high reviewed the full diff against `HEAD` before release.
- **Word ceilings adjusted** in `tests/toolbelt/test-word-counts.sh` for the ten files where replacing telegraphic shorthand with complete sentences pushed past the prior limits: `code-reviewer.md` (525 to 540), `iteration-mode.md` (240 to 255), `writing-plans/SKILL.md` (1,740 to 1,770), `ux-gate/SKILL.md` (1,200 to 1,230), `ux-gate/matrix.md` (1,580 to 1,660), `ux-gate/reviewer-prompt.md` (870 to 900), `delivery/SKILL.md` (1,020 to 1,140), `delivery/branch-lifecycle.md` (360 to 385), `delivery/implementer-prompt.md` (770 to 810), and `agent-routing/SKILL.md` (710 to 745).

## v10.14.0 (2026-11-20)

The UX reviewer works from a tuned prompt. Ten measured rounds on 11 screenshots of shipped screens, graded blind against 118 known defects, found two ideas that matter and ten that do not. A mid-tier reviewer went from finding 41% of the defects to 69-75% across five runs, with at most two false statements per run.

- **The reviewer's prompt is its own file**, `skills/ux-gate/reviewer-prompt.md`. Before judging, the reviewer writes an inventory of each surface's facts, controls, text styles, containers, and space, then compares the entries with each other. It then judges as the person using the screen and as a career designer. This inventory step is the larger gain: without it reviewers stop after about three problems.
- **The design reference is read last.** Read first as the standard, it narrowed the review to its own rules and other real defects fell from 73% found to 54-58%. Read last, with nothing dropped, it cost nothing.
- **Each surface names its focus**, the changed component or the whole screen. The reviewer studies the focus and gives the rest of the page a short fit check.
- **One reviewer per changed page**, in parallel when a boundary changes several, with each surface's states and widths kept together. The twelve-image limit is gone. One reviewer handed 11 unrelated screens found 64% where smaller sets found 69-75%.
- **The implementer's self-check covers the changed piece** in its tidy and hardest states at phone and desktop widths, the hardest state at tablet width, and the whole screen once per width. It continues until the captures break no rule in the design reference, where it stopped after two passes.
- **The fix loop ends on a condition.** It repeats while each re-check closes findings. A finding goes to your human partner when the implementer reports it fixed and the reviewer still finds it open. Before, it stopped after two rounds.
- Fix rounds stay with the same implementer. Across 157 fix rounds in one consuming project a resumed implementer took a median of 23 requests and 6.5 minutes, about half the cost of fresh agents on comparable fixes. That is not a paired test.
- Not kept, each inside the 3-point run-to-run noise or worse: a reference image of a good screen, enlarged detail crops (two to four times the input), a slimmer inventory, the reference as a checklist without the inventory, severity labels as triage, and wording that invites the reviewer to call a screen good. Higher effort on the same model found no more.
- Word ceilings: `ux-gate/SKILL.md` falls to 1,200, the new reviewer prompt is 870, and `delivery/implementer-prompt.md` rises from 750 to 770.

## v10.13.0 (2026-11-20)

The UX reviewer judges how a screen looks, and reports everything it finds. A blind test on 11 screenshots of shipped screens, graded against the product owner's list of defects, showed reviewers stop after about three problems and file visible defects, such as a half-outlined button or an empty band beside truncated text, as taste. This release removes the two instructions that encouraged both: the five-finding cap and "leave your own style preferences out".

- **The reviewer's prompt changed.** It judges look as well as clarity against the design reference, asks whether same-job controls match, whether space sits empty beside cramped content, and whether the screen looks planned, and reports every defect, ranked. A nit is now a preference the design reference does not back. A screen not sent as a reference is not precedent.
- **The implementer rereads the project's design reference before its self-check**, and checks the tidy and the hardest state against it.
- **The UX gate and the code review run together** on the same head, and their findings go to the implementer in one dispatch. Before, the review waited for the gate and its fixes.
- **Screen data comes from the seed, then `setup`, then a fixture** for what neither can produce, reusing an existing body. In one consuming project about a third of the faked responses carried data the seed already held, and most fixture bodies were repeats of another.
- Word ceilings rose for `ux-gate/SKILL.md` (1,460 to 1,510) and `delivery/implementer-prompt.md` (700 to 750).

## v10.12.0 (2026-11-15)

A hill-climb campaign keeps each agent's context small. A measured 13-round climb re-read about 3 billion cached tokens, nearly all of it fixers carrying 5 to 11 problems in one context that grew to 400 to 500K tokens; loops and retries were under 5%.

- **The round is leaner.** A fresh actor re-runs each scenario awaiting a re-test, one dispatch each, and one more actor tries a new scenario. A triage step, routed as `planner`, writes the round's plan: each problem's decision, a definition of done visible on screen, and fixer contracts of one screen each, sized to finish within about 300K tokens, with server and data work in its own contract. One integrator runs the project's own checks for the combined change and re-runs every fixer's capture.
- **The orchestrator only dispatches and keeps records.** It passes reports and plans as file paths and never reads them in detail, sorts problems, or touches code, so a campaign runs on a mid-tier model at medium effort.
- **Fixers check their own work cheaply.** Each fixer works in its own worktree when the project allows it, captures each fix through the project's capture harness, replaying the actor's path, and opens a capture's images in one step. A state after a write comes from the harness's setup or fixtures, so every replay starts from the same state.
- **A saturated actor ends the climb.** Two rounds of kept fixes with flat scores, while each actor names different problems, means switch the actor's model family or stop.
- **Native Opus 5.5 high subagents compact at 300K** (`autoCompactWindow: 300000`), so one long fix no longer re-reads a near-1M context on every call. Cross-harness launches read no agent definition and keep their default.

## v10.11.1 (2026-11-12)

- **Secondary text alone is no longer a defect.** The implementer and the UX reviewer now ask whether a fact the reader needs is hard to find or read, where they asked whether it was shown as minor text. Required detail may sit in secondary text when the hierarchy stays clear. GPT-6.1 Sol raised this in review of a consuming project.

## v10.11.0 (2026-11-12)

The agent that builds a screen now looks at it, and the UX reviewer may judge how it reads.

- **The implementer captures every visible change and opens the images before it replies.** Its shot list covers the whole screen at phone and desktop widths, the narrowest container the piece appears in, and its hardest data. It fixes what it sees and captures again, for at most two fix passes. Before, it wrote a shot list and never viewed the result.
- **A plan task that creates or reshapes a screen carries a `Layout:` field.** It says who uses the screen and what they decide there, the facts in order of importance, where the main action sits, and how it adapts when narrow. The implementer stops with `NEEDS_DECISION` when a new screen has neither a `Layout:` nor a screen to match. The plan reviewer challenges a missing or vague one.
- **Plans share what a fact means, and each screen arranges it.** A list row and a confirmation dialog may lay the same facts out differently, and share a layout where it fits both.
- **The UX reviewer's instructions changed.** Criteria are a floor, so it reports a clear usability or hierarchy defect no criterion names. It answers fixed questions about each surface, returns at most five findings per review, and may return none. It gets whole-screen views, the narrowest container, and at most twelve images per review.
- **A nit no longer has to be fixed.** Blockers and shoulds are fixed; the implementer takes or declines each nit with a reason. The re-check only confirms each fix and checks neighboring states, and there are two fix rounds where there was one. A defect still open after the second goes to your human partner at its original severity, where before it was downgraded to Minor.
- **The gate now also runs when a change alters the facts a screen shows.** A typo fix or an isolated color or spacing change still skips it.
- **Delivery keeps the captures.** Every capture folder is copied into `<workspace>/boundary-N-ux/`, listed in the closing message with the head it was taken at, and left in place at cleanup. A screen the PR monitor changes after publication is not captured again; the closing message names it.

These changes come from tracing six shipped screens back through the pipeline, and from reviews by GPT-6.1 Sol and Muse. No test against an agent without the changes was run.

## v10.10.0 (2026-11-09)

Claude Fable 5.2 replaces Fable 5.1.

- **The bundled `fable-5-1-*` agents are now `fable-5-2-*`** (low, medium, high, xhigh).
- **Default routing:** the planner is Fable 5.2 high, the implementer stays Opus 5.5 high with Fable 5.2 medium kept for the occasional tricky or sensitive task, and Claude-written work is reviewed by GPT-6.1 Sol xhigh.

## v10.9.0 (2026-11-07)

One skill now covers improving what exists, at two sizes.

- **A new `hill-climb` skill loads when an agent is asked to improve an existing screen, workflow, or product outcome through measured attempts.** A quick run improves one screen or workflow in one session. A campaign runs several rounds toward a target across many inputs, with a written contract, scripted checks proven before any actor runs, fresh blind actors, and problem groups that count as fixed only after a fresh actor re-tests them on the original input. A new `scripts/scoreboard` checks the campaign records and blocks the next fix round until those re-tests exist. Routing gains an `actor` reviewer specialty, and an actor on a visual task needs a vision-capable model.
- **`ui-hillclimb` is folded into `hill-climb` as its quick size and removed.** Its behavior carries over, with one change at the end. A kept result now goes to `requesting-code-review`, and merging still stays with your human partner.

## v10.8.0 (2026-11-04)

A new skill improves an existing screen in a few small, checked steps.

- **A new `ui-hillclimb` skill loads when an agent is asked to improve an existing screen or workflow, from polish to redesign, while it keeps showing the same information.** Changing what a screen shows stays with `interactive-design`. The agent records the starting version, writes down one improvement it can check and the behavior that must keep working, then tries up to three ideas. It keeps an idea only if it passes that check and beats the best version so far. A separate reviewer then compares the starting version and the final version without knowing which is which. It sees only the screens the change touched, plus the screen before or after one when it needs that to follow the flow. If no idea was kept, the review is skipped and the starting version stays. The skill reports back to your human partner and does not merge. GPT-6.1 Sol and Muse reviewed the wording. No test against an agent without the skill was run.

## v10.7.2 (2026-11-01)

A post-merge review of `typescript-best-practices` found three corrections.

- **The `isNonEmpty` example now works in `.tsx` files.** It was a generic arrow function, which TypeScript reads as JSX there.
- **The `satisfies` rule warns about narrower types.** `{ enabled: true } satisfies { enabled: boolean }` makes `enabled` the type `true`, so assigning `false` fails. Agents now annotate a value that will change later.
- **The exhaustiveness rule targets the real problem.** A `default` with no `never` check lets a missed variant compile. A `default` that does the check is fine, which the old wording ruled out.

## v10.7.1 (2026-11-01)

`typescript-best-practices` moves closer to Lauren Tan's original.

- **The Object args rule is back.** Agents now pass several arguments to a function as one object, except on hot paths such as per-frame rendering, tokenizers, and parsers. It replaces the narrower rule that covered only parameters that could be swapped by accident.
- **Three pieces of her reference file are back:** the example of a type guard that checks less than it claims, the checklist for removing a cast, and the before-and-after for "Simplest total type". The checklist has one correction: for a claim the compiler cannot express, it now says to use a branded type or assert with a comment, because `satisfies` cannot do that job. The lookup list points to the two new sections.

## v10.7.0 (2026-11-01)

A new skill keeps agents from silencing the TypeScript compiler when they write or edit `.ts` and `.tsx` files.

- **A new `typescript-best-practices` skill loads when an agent writes, edits, or critiques a TypeScript file, not when it only reads one.** It is adapted from Lauren Tan's skill in cursor/plugins, under the MIT license, and cut from 16 rules to 10. The rules cover splitting states into their own types, fixing errors instead of suppressing them, avoiding casts and `!`, parsing outside data where it enters, and making a new variant break the build. A short lookup list in the skill points to a worked example for each common case. In a small test task with no skill loaded, three of three agents used `!` or `as`, accepted `null` as a date (which zod turns into 1970), and took three swappable plain strings. On the same task with the near-final wording, none of the three did. Review then made a few small wording corrections, and the final text was not re-run.
- **The word-count test no longer caps the total across all skills.** The limits on individual files stay.

## v10.6.0 (2026-11-01)

UX captures now do the risky and repetitive parts themselves, implementers hand over the shot list, and orchestrators notice an agent that stopped moving. All three come from a two-day, 25-PR UI program in a consuming project.

- **Every capture blocks writes, with no off switch.** Each browser context `ux-capture` opens lets a GET through, answers a request that matches a fixture locally, lets through only the project's named allowances, checks each redirect again, and aborts everything else, WebSockets included. Every answered or aborted request is listed. Before, each runner hand-wrote this guard, and a debug re-run without it may have marked a message read in the database.
- **Every shot names its target, and a shot that cannot find it fails.** The tool scrolls the target into view, including inside nested scroll containers, crops to it, records its box, and checks its text when the matrix gives `expectText`. A missing, zero-size, covered, or wrong-text target writes no image and exits 1 with the reason, instead of capturing something else.
- **Fixtures, real-data setup, and sign-in live in the matrix and the project config.** Fixtures answer a URL and method with a status and a JSON body or file. A short `setup` list creates real data once through the signed-in session, and its response values fill `{{name.field}}` in routes and selectors. Setup calls that would send, charge, or sync are blocked by a list the project can replace. A new per-project `.toolbelt/ux-capture.json` holds the app start command, the sign-in, capture-only CSS, guard allowances, and the block list. Sign-in opens the app's own dev login with parameters such as a role; each pathway can pick its own identity or run signed out, and every session file is deleted when the run ends. Form-filling steps remain only for apps without a dev login.
- **Before-and-after pairs, retakes, and a reused app.** `--base-ref` serves a temporary checkout of the base and removes it afterwards; `--base-url` uses a base that is already running. Either pairs each before image with its after image. `--shot` retakes named shots into a new folder. An app already answering is reused; otherwise `app.start` runs and is stopped at the end.
- **The tool writes the reviewer brief.** `brief.md` has numbered images with absolute paths, the criteria, the not-reached list, findings, measurements, the request log, and setup calls, in the order ux-gate sends them.
- **A `pointer` step proves hover and drag in a real browser.** It moves in small steps and fails when a named element disappears on the way or the click target is not under the pointer.
- **Implementers write the shot list.** Their reply now names a shot list in the capture format and, for pointer-sensitive changes, the real-pointer result. Delivery sends a reply missing either back, and passes the shot list to the gate runner.
- **A stall watchdog for background agents.** A new `agent-routing/scripts/stall-watch` exits when an agent's transcript has not changed for a set time (45 minutes, 120 for PR monitors). Agent-routing tells orchestrators to keep it armed whenever they wait, that a status ping cannot reach a stuck agent, and to put a 10-minute timeout on every shell command in each dispatch prompt. Delivery's liveness step uses it.
- **Breaking:** every capturing step needs `target`, and a pathway needs explicit `steps`.

## v10.5.0 (2026-10-24)

A new command gets several models to pitch their own take on a feature, then folds the best parts into one proposal.

- **A new `quorum` skill gathers independent proposals from models you pick.** Start it with `/quorum`. Agents never load it on their own. It asks which models should write and at what effort, and whether one more model should review the result, then plays the lineup back and waits for you to confirm before it dispatches anything. Each writer gets the same brief and works without seeing the other drafts. The brief asks for a strong view of what to add, remove, or improve, with no bad ideas at that stage and boiling the ocean allowed. Writers read the codebase first and, where the topic calls for it, look at competing products, what people say they like and dislike about them, and what people keep asking for. A writer who can dispatch subagents routes those searches through agent-routing. Drafts land under `.toolbelt/quorum/`, one file per model, with the folded proposal beside them. The fold keeps each idea it keeps at the strength its writer argued for, names the disagreements, and says why it cut what it cut. An approved proposal enters brainstorming as the starting brief. A proposal you do not want to build yet is saved and the skill stops.

## v10.4.0 (2026-10-24)

A new command cuts AI tells from writing, and `writing-plans` has shorter sentences that name who acts.

- **A new `unslop` skill edits writing to remove AI patterns.** Start it by name. Agents never load it on their own. It is adapted from Lauren Tan's skill in cursor/plugins, under the MIT license. For a skill, `AGENTS.md`, `CLAUDE.md`, or a prompt template, it first separates the exact formats agents rely on from the prose and edits only the prose. Those formats are headings, field labels, table headers, reply words, commands, code, defined terms, and `<Bad>` examples. It reports a heading or term it thinks should change instead of editing it. It keeps judgment an instruction grants on purpose, adding what the agent reports instead of narrowing it to a pass/fail test.
- **`writing-plans` was reworded by Muse with unslop.** Headings, field labels, and the PR table are unchanged, so `plan-check` and `task-brief` behave the same. Sentences are shorter and name who acts, and the `Reuses:` definition lists its three options in one sentence. One rule is new: a planner proposing a new shared piece says what it improves and how a reviewer would see it. A new good/bad pair contrasts a contract with a code body written into the plan.
- **`writing-specs` shows a good and a bad What already exists section.**
- **Smaller wording fixes** in ux-gate, its matrix reference, the code reviewer, and `configure-routing`. ux-gate now names a shared formatter, data hook, or fixture alongside components, styles, and tokens as changes that make a matching screen a changed surface. One rule is new: an implementer who switches to a better shared piece says what makes it better.

## v10.3.0 (2026-10-24)

A project's agent routing can now be set by describing it, instead of writing the routing file by hand.

- **A new `configure-routing` skill writes the routing file.** Start it by name and say in plain language which model should do each job. It drafts `.toolbelt/routing/claude.md` and/or `.toolbelt/routing/codex.md` in the project's main checkout, shows the whole file, and writes it only after you confirm. A job you do not mention keeps the assignment it already has, or the bundled default's line in a new file, and the skill says which ones did. A free-form routing file is converted to one line per job, keeping every existing assignment, and the skill shows which old line became which new one before writing. Only a person can start it: `disable-model-invocation` keeps Claude Code from loading it on its own, and `allow_implicit_invocation: false` does the same in Codex. A new session picks up the written file.

## v10.2.0 (2026-10-24)

Specs and plans now say what the app already has, so work reuses it instead of building a second copy beside it.

- **Every plan task carries a `Reuses:` line.** It names the existing code the task uses or extends, the shared piece it creates, or why there is none. `plan-check` requires it, and a bare `none` fails. Add `Reuses:` lines to in-flight plans before delivery, or delivery will send them back to planning.
- **Every spec has a What already exists section.** At the level of screens and concepts, it says where the app already shows the information or makes the calculation, and what has to stay the same when it appears in more than one place.
- **A new `lookup` route takes narrow questions.** It answers by path, symbol, and one line, and stops at the first complete answer. Wide questions still go to `explorer`. A project routing file with no `lookup` line keeps working: lookups use its `explorer` route.
- **UX review compares against the matching screen.** When a plan or prototype ledger names a screen to match, ux-gate captures that screen beside the changed one and the reviewer reports differences in hierarchy, spacing, information order, and actions that nothing explains. A matching screen the change does not reach is a reference only, so a problem already on it never fails the gate. If the change reaches that screen through a shared component, style, or token, ux-gate reviews it as a changed screen too.

## v10.1.0 (2026-10-20)

Cuts CI spent on tiny PRs and blind reruns.

- **A quick task may carry several small fixes.** Each fix is one task in the same mini-plan, and they ship together in one PR.
- **Plans fold tiny boundaries into a neighbor.** A boundary under about 100 changed lines joins a neighbor unless it needs its own release order, `Risk`, or revert.
- **Monitors read a failure before rerunning.** A failing check's log is read first, and a rerun happens only for a cause outside the PR.

## v10.0.0 (2026-10-17)

Rebuilds delivery around one strong implementer per PR with one independent review behind it, moves deterministic checks into scripts, and cuts `skills/` from 32,752 words to under 13,500.

- **One implementer per PR.** It receives every task brief at once, commits after each task, and stops only for a behavior, contract, or money decision the plan does not make. No per-task reviews or pause points.
- **One local review per PR, before publish.** The plan's `Risk` column sets its effort, and `Risk: none` skips it. Boundaries over 2,000 changed lines split the review across up to three reviewers. The PR's review providers are the second reviewer.
- **Parallelism is per PR.** Up to three implementers run on independent boundaries; a worktree policy may set a lower limit. Execution tracks, sub-worktrees, and integration tasks are gone.
- **Implementer reports come back as the reply.** Delivery saves each to `boundary-N-report.md`, and the ledger points at it.
- **Plans specify contracts, not code.** Tasks carry `Files`, `Contract`, `Proves`, and `Verify`; plans gain `## Risks` and a `Risk` column.
- **Plans catch what reviews kept catching:** the search for every list of a new union member, every other way into each invariant, and scripted rewrites run twice.
- **A finding is about a pattern.** Whoever fixes a finding fixes every sibling the same search finds, or lists each one left.
- **One testing rule, stated once** in test-driven-development: guards and bug fixes are test-first with the mutation check; everything else writes tests alongside.
- **Rebase once, at publish.** Delivery rebases before the review; the monitor owns rebasing after that.
- **A fresh monitor carries PRs to merge,** one per chain. After two provider rounds, low-severity findings that touch no data, security, or money may move to a `## Follow-ups` list, unless the PR policy forbids it.
- **Routing defaults:** high-effort implementer and reviewer, low-effort monitor (medium for money PRs), and a reviewer on a different harness from the implementer.
- **Sizing is advisory:** three to nine tasks and 1,000–4,000 changed lines per PR.
- **Scripts take the deterministic checks:** new `plan-check`, `pr-state`, and `dispatch-prompt`, and `review-package` path slices.
- **Tests check structure, not wording.** `test-doctrine.sh` checks links, script paths, skill names, all-caps emphasis, and filler phrases; the phrase-needle tests are deleted.
- **Prose follows current model guidance:** plain imperative sentences, no shouting outside gate blocks, and subagents only for large independent work.
- **Authoring guidance is one skill.** `writing-for-agents` merges into `writing-skills`, and the pasted best-practices page becomes a link and eight rules.
- **`dispatching-parallel-agents` is deleted.** Its one surviving rule lives in `using-toolbelt`.
- **Historical plans and specs are deleted** from `docs/toolbelt/`. Git keeps them.
- **Breaking:** `orchestrating`, `subagent-driven-development`, `dispatching-parallel-agents`, and `writing-for-agents` are removed. Delivery's scripts live under `skills/delivery/scripts/`.

## v9.0.0 (2026-10-14)

Cuts the repeated checking and orchestrator churn that made long deliveries slow and expensive.

- **Test what changed; CI runs the full suite.** Implementers, reviewers, and monitors run the tests related to the changed files plus incremental typecheck and lint. Publishing a PR no longer runs the full suite locally; merging locally without CI still does.
- **First-run notes replace seen-red fights.** Implementers note each new test's first failing run. Reviewers judge whether the test is good, and never send work back only because the note is missing.
- **Per-task review only for risky tasks.** Tasks touching money, auth, tenant scoping, migrations, or shared contracts carry `Review: per-task`; the rest are covered by the boundary's final review. One implementer may carry a whole boundary.
- **Append-only ledger at gates.** `subagent-driven-development/scripts/ledger-append` writes timestamped lines; orchestrating owns the list of allowed lines. No per-turn status writes.
- **Open questions don't stall the run.** Impactful questions go to your human partner, unblocked work continues, and anything blocking for a day is raised.
- **Same-file boundaries combine or stack** under one monitor; task size limits are higher. Plans hold decisions, contracts, and risks, not implementation code. UX gate gets one fix round. Sweeps never block merges.
- **Local-gate carry uses `git patch-id --verbatim`**, so whitespace changes no longer carry. Provider reviews run again on every new code head.
- **Breaking:** plans no longer carry an `## Agent Routing` section. Routing comes only from the routing text (or your human partner's direct instruction); ledger routes are audit records.

## v8.0.0 (2026-09-26)

Agent routing is plain English, one file per orchestrating harness, instead of JSON behind a resolver script.

- **Routing is text you edit.** A project writes `.toolbelt/routing/claude.md` and `.toolbelt/routing/codex.md` in its own words, including judgment calls like "low or medium depending on depth." A session-start hook injects the file for the running harness in an `<AGENT-ROUTING>` block, so a model never has to pick its own file. Bundled defaults live in `skills/agent-routing/routing/`.
- **One edit reaches every worktree.** The hook reads the file from the main checkout, not the current branch, so branches cut before a routing change no longer carry a stale copy.
- **Codex needs one setup step.** Codex no longer runs plugin hooks: run `scripts/setup-codex-routing` once per machine, then trust the hook when Codex next starts.
- **Breaking:** `.toolbelt/agents.json`, `skills/agent-routing/defaults.json`, and `resolve-agent` are removed. A plan's `## Agent Routing` section is now plain words that override the routing text for that plan.
- Bundled Claude agents add Sonnet 5.5 (low, medium, high, xhigh) and Haiku 5.5 (medium, high, xhigh).

## v7.13.0 (2026-09-23)

Rewrites the workflow prompts for Opus 5.5: less restatement, and decisions move into the plan so implementers only write code.

- **Plans own the decisions.** Each task carries a Contract, Decisions, a Proves list (behaviors the plan decided, plus `(guard)` items that must be seen failing), and a Verify mode: `test-first`, `test-with`, or `checks-only`. Tasks can be larger (up to about 15 files); split them when parts can run in parallel. Plans wait for approval unless the session says otherwise.
- **Implementers decide only code.** Names, signatures, error codes, data shapes, and file lists come from the plan; anything else is NEEDS_CONTEXT, and your human partner's answer becomes a ruling appended to the task brief. Implementers test the happy path and every behavior the contract implies, not only the Proves list, and run a mutation check.
- **Reviewers look past the plan.** Task and final reviewers check unhandled inputs and states, data mishandling, lifecycle gaps, and broken callers, tracing one hop out. Every finding needs a reachable scenario. `plan-mandated` and `plan-gap` findings go to your human partner, not the fix loop. The fix loop always re-reviews, for up to two rounds.
- **Shorter supporting skills.** TDD, writing-good-tests, requesting and receiving code review, and systematic-debugging are rewritten short; debugging's pressure tests, creation log, and defense-in-depth doc are removed.
- **Delivery, pr-monitor, finishing, and worktrees are restructured.** One ledger line per boundary, rebase records, and cleanup steps delivery can run itself. SDD refuses to implement on main or master, and a sandboxed worktree fallback branches in place.
- Bundled Codex agents route to GPT-6 models.

## v7.12.2 (2026-09-22)

- Claude routes and bundled agents move from Opus 5 to Opus 5.5 (`opus-5-5`, `claude-opus-5-5`).

## v7.12.1 (2026-09-20)

- Agents stop the long-running processes they started — dev servers, watchers, browsers — before their final report, or name what they left running and who stops it. The rule lives in verification-before-completion; interactive-design, ux-gate, and finishing-a-development-branch each stop what they start.

## v7.12.0 (2026-09-16)

Reduces what the orchestrator reads after an audited delivery whose root session carried 764K characters of unnecessary reports, reviews, and skills.

- **Reviews are files.** Task reviewers, re-reviewers, the final code reviewer, and the UX reviewer write their report to a review file and return a short verdict: counts, one line per Critical, Important, or ⚠️ item, and the path. The implementer fixes from that file; fix dispatches and re-reviews carry the path, never pasted findings.
- **The orchestrator reads return messages only.** Briefs, reports, reviews, diffs, logs, and capture evidence move between agents by path, and the orchestrator asks the owning agent for an excerpt rather than opening the file.
- **pr-monitor publishes and owns the PR through merge.** Delivery hands it the branch once the final review is clean; it runs finishing-a-development-branch, opens the PR, fixes findings inline in its own session, and lets the awaited providers' next round re-review, with no local review of fix rounds and no fixer dispatch. It returns on merge, a durable blocker, or a design decision requiring escalation, never on a round count. Project policies no longer decide who fixes.
- **New `orchestrating` skill.** The session agent's complete read list: the plan, delivery and branch-lifecycle.md, SDD and its prompt templates, parallel-tracks.md when needed, code-reviewer.md, agent-routing and its brief, using-git-worktrees, ledgers, and script-returned paths. Every other skill is a dispatch target, so the orchestrator never opens pr-monitor, ux-gate, finishing-a-development-branch, or project policies those agents read. Delivery and SDD enter through it.
- **`scripts/token-audit`.** Reads one Codex rollout or Claude Code transcript, follows its child sessions, and prints per-agent token totals, the largest tool outputs classified by what was read, wait and repeat-read counts, and the biggest context jumps with the call that caused each. No more hand-parsing session logs to find waste.
- **ux-gate runs in a dispatched gate runner.** The runner captures, dispatches the UX reviewer, and returns the verdict and review-file path; the orchestrator routes the file to the owning implementer and resumes the runner. Implementers author their own smoke matrix from the ux-gate reference and project policy instead of receiving one built by the orchestrator.
- **Implementers can rebut.** A finding that is wrong for the codebase gets a `REBUTTED:` row with the reasoning and evidence instead of a code change; the re-review judges whether the reasoning holds, and the orchestrator adjudicates rather than re-dispatching.

## v7.11.1 (2026-09-15)

- The no-polling rule in subagent-driven-development now applies between waits only: after a wait times out, the agent inspects the task once and decides whether to wait again or stop it.

## v7.11.0 (2026-09-15)

Cuts the usage cost of long-running sessions, measured across 115K Claude Code requests.

- **No polling.** Implementer prompts, the SDD orchestrator, delivery, and pr-monitor all say the same thing: wait with one blocking call, never poll, sleep-loop, tail logs, or run keep-alive commands. A subagent cannot end its turn while background work runs, and every extra turn re-sends its whole context.
- **Compaction injects a pointer.** The SessionStart hook injects the full using-toolbelt skill on startup and clear only; after a compaction it injects three lines, since the harness re-injects invoked skills itself.
- **pr-monitor defers to the project policy** on who fixes findings and how to wait. Without a policy it fixes inline and waits one bounded interval.
- **Routing has three layers, not five.** `agents.json` keeps `roles` and `reviewer_specialties`; the `harnesses` and `workflows` layers are retired and fail resolution with a message. Workflow-specific routes live in the plan.

## v7.10.0 (2026-09-07)

Shortens skill instructions and adds portable browser evidence capture for frontend verification.

- Removes repeated instructions, vague wording, unsupported claims, and project-specific examples.
- Limits UX model review to new flows, material interaction/layout/responsive changes, or explicit requests. Screenshot coverage scales with the change; task smoke checks need no model reviewer.
- Adds browser capture with keyboard and focus assertions, optional image-free steps, accessibility and font checks, and errors that block verification instead of passing silently.
- Keeps parallel tracks within one PR boundary, serializes primary-worktree operations, and preserves recovery records until delivery finishes.

## v7.9.0 (2026-09-01)

Rewrites the planning and delivery skills in plain language and changes the
rules they carry: plans ship work in parallel tracks, review closes without a
second pass when nothing downstream depends on it, and delivery can run
dependent pull requests as a chain.

- **Execution tracks are the default in plans.** `writing-plans` requires a
  track breakdown, and a task's Files block is closed at 8 files.
- **The plan template's RED step names one failure per test.** A guard counts
  as proven red only when it is shown failing against code that lacks the
  guard.
- **The fix loop re-reviews only when it must.** A task returns to the
  reviewer when its Produces block is non-empty or a finding was Critical;
  otherwise the orchestrator closes it against a fix-report table.
- **Delivery runs dependent boundaries as PR chains.** Each chain gets one
  `pr-monitor`, and ownership of a branch passes to the monitor once the
  branch is published.
- **`pr-monitor` owns a chain by four rules** — lowest layer first, fix in the
  owning layer with a layer-by-layer rebase, one topology writer, merge
  bottom-up — and stops waiting on a review provider after 20 minutes.
- **`using-git-worktrees` accepts a caller-named source ref** instead of always
  branching from the current head.
- **Plain-language rewrite with enforced word-count ceilings.** The planning,
  execution, and shipping skills were rewritten to one idea per sentence with
  restatements and rhetorical framing removed;
  `tests/toolbelt/test-word-counts.sh` now fails on any of those files that
  grows past its ceiling.

## v7.8.0 (2026-08-12)

Adds a second frontend-first path to brainstorming's offer, integrating the
claude-design-handoff plugin.

- **Frontend-first offer gains a Claude Design variant.** When the
  `design-fidelity-prep` skill is available (claude-design-handoff plugin),
  the offer names both paths: build the real frontend in-repo
  (interactive-design, unchanged) or design on the Claude Design canvas first,
  with the repo prepped by design-fidelity-prep and implementation re-entering
  through design-fidelity-implement. Checklist item 6, the terminal-state
  line, and After the Design carry the new conditional exit. Without that
  skill installed, brainstorming is unchanged.

## v7.4.1 (2026-08-05)

Constrains the task reviewer's evidence gathering. Production AGX logs showed
high-effort reviewers re-reading documents, opening other tasks' briefs and
reports, running `git blame`/`git log` archaeology, tracing untouched code
across the app, and re-running test suites — roughly 3× the implementation
time spent on review.

- **The task reviewer gets a closed evidence set.** Brief, report, review
  guidance, and diff file — each read once. Reads beyond those four must
  verify a specific suspected finding and be named in the report; git
  history, other tasks' artifacts, the plan/spec, and untouched code beyond
  one targeted look per finding are out of scope regardless of
  justification. At most one focused test run. Thoroughness is measured by
  findings per read, not reads.

## v7.4.0 (2026-08-01)

Recalibrates planning and dispatch prompts for near-parity implementers. The old split — a strong planner writing code for a weak implementer — produced plans up to 9,861 lines (72% code fences) of never-executed code that implementers copied with the authority of an approved document. The new split: the plan decides everything; the implementer writes the code.

- **Plans specify contracts, not implementations.** `writing-plans` gains a Plan Altitude section: complete code only for the data model (schema, migrations, shared types — once, in a `## Data Model` section at the top); signature stubs with error behavior for functions; exact method/path/shape/status for endpoints; one line per test (name — setup — assertion); `path:line` precedent for anything with one. The altitude test replaces "show the code": a step is specified when two capable implementers would produce behaviorally interchangeable code. Self-review, the cross-harness plan gate, and the plan reviewer prompt all police altitude. Verified by micro-test: 4/4 new-wording reps produced contract-shaped tasks; 2/2 old-wording controls reproduced the full-code failure.
- **The implementer prompt sheds low-trust guardrails.** The mandated mutate-and-revert ritual for negative tests becomes a principle with the evidence method left to the implementer; three separate ask/escalate blocks collapse into one with concrete triggers; file organization within the task's surface is the implementer's call, reported rather than halted on. The gate-is-a-separate-command rule leaves the standing prompt (it remains in `subagent-driven-development` and as a `writing-plans` gotcha class for the plans that need it).
- **Discovered out-of-scope bugs get an explicit policy.** Fix inline when trivial and tightly coupled to the change; otherwise report for the controller to plan. Never expand the diff chasing one.
- **Reviewers read what judgment needs.** The task reviewer's diff-only mandate (with its carve-outs) becomes one principle: start from the diff, read further only where a judgment needs it, name what you checked. The whole-branch reviewer drops its twenty-question checklist battery and DO/DON'T list — dimensions plus calibration carry the review. The anti-thrash guards stay: reviewers still don't re-run suites to confirm reports, and implementers still never arrange their own review.

## v7.3.1 (2026-07-30)

Fixes agent routing when Toolbelt is installed as a plugin rather than checked
out inside the consuming project.

- **The routing resolver is anchored to its installed skill directory.**
  `agent-routing` now invokes `resolve-agent` from the absolute directory that
  contains its loaded `SKILL.md`, instead of treating `scripts/resolve-agent`
  as relative to the consuming project's working directory. `using-toolbelt`
  explicitly loads the routing skill before dispatch, while `writing-plans`
  and `writing-specs` defer to that single path contract instead of publishing
  duplicate project-relative commands.

## v7.3.0 (2026-07-28)

Leaner planning guidance and updated default agent routes.

- **Brainstorming drops two redundant mandates.** The one-question-per-message and repeated YAGNI rules are gone, leaving the surrounding guidance to scale discovery and design to the work.
- **Plan review is explicitly cross-family.** A plan written by Claude must be reviewed by GPT, and vice versa, rather than relying on model-identity independence alone.
- **Default routes reflect the daily workflow.** Claude Opus 5 now leads implementation, exploration, planning, errands, and monitoring, while Codex GPT-5.6 Sol leads independent review; native dispatch and in-context bounded reads are preferred where available.

## v7.2.0 (2026-07-26)

Six guardrails closing gaps the same parallel-lane run exposed after v7.1.0 shipped.

- **A gate is a separate command.** Toolbelt mandates a project's quiet-run wrapper for suite output but never said what it costs: a buffered wrapper releases nothing until the command exits, so any check reading that command's own output confirms the precondition only after every write has landed. `subagent-driven-development` and the implementer prompt now state that a check deciding whether something runs is its own command, run to completion first, and `writing-plans` carries the timing variant of "checks that can't fail."
- **Deletions account for the coverage they remove.** Tests for behaviour a deletion keeps share files, blocks, and fixtures with tests for behaviour it removes, so a change correct about code is silently wrong about coverage — the compiler is quiet, the suite is green, and the assertions are gone. A new gotcha class requires the coverage-delta inventory and relocation proved green before the delete lands; the task reviewer checks for it.
- **Orchestrator returns carry a question.** The rule against progress check-ins covered only a human partner. It now covers a dispatched orchestrator returning to its dispatcher: return a decision you cannot make, a completed handoff, or a durable block.
- **Completion notifications are not terminality.** Background agents notify whenever they momentarily hold no live children, and one task may notify several times. `delivery` reads terminality from the monitor's returned merge state and the PR itself.
- **Provider staleness is a named condition.** `pr-monitor` keeps a consecutive-miss count per provider and records a provider silent across two requested heads in the PR body *before* merging, leaving the policy file to decide whether it blocks. A provider that never recovers withdraws its independent judgement from every head after the first while all the merge conditions still read clean.
- **The documented SDD workspace path matches the one the script creates** (`<plan-basename>-<digest>`).

## v7.1.0 (2026-07-26)

A comparison against upstream Superpowers v6.2.0, plus findings from an overnight run of eight PRs across five parallel worktree lanes. The theme is catching problems before implementation rather than improvising around them mid-task.

### Planning

- **`writing-plans` explores before it drafts.** It went from scope check straight to file structure, mapping files and drawing task boundaries without reading the code those tasks would touch. It now fans out explorers per surface first, hunts a named taxonomy of gotchas — assertions that can never pass, checks that can't fail, tooling traps, ordering prerequisites, shared contracts, environment drift — and requires each one leave the pass either resolved in the plan or named with an instruction to escalate. A gotcha that is neither is a plan defect, alongside the other placeholder failures. Findings land per-task and plan-wide, and the plan reviewer may fan out its own explorers rather than reading the plan as a document.
- **Plans get a review gate.** Required, mirroring the one `writing-specs` already had, resolved through a new `plan` reviewer specialty. Note that independence is enforced on model identity, not family: configure the `plan` specialty to a different family than `planner` if you want cross-family review.

### Subagent-driven development

- **The fix loop is bounded.** Three rounds per task: rounds 1-2 resume the original implementer, round 3 dispatches a fresh one. At the cap a breaker trips — adjudicate each open finding, park it with a ruling in the ledger, or stop on load-bearing ones. Previously "repeat until approved," with no exit. Adjudicating before the cap is forbidden; it is pre-judging with a different name.
- **Re-reviews are scoped.** A new template verdicts each finding ADDRESSED or NOT ADDRESSED, confines new-breakage hunting to the fix diff, and routes out-of-scope observations to the ledger where they cannot extend the loop.
- **Workspaces are scoped per plan.** A flat `.toolbelt/sdd/` meant two plans overwrote each other's `task-N` briefs and misread each other's ledgers. Directories are now the plan basename plus a digest of its repo-relative path, so same-named plans in different directories stay separate.
- **Negative assertions carry evidence they can fail.** For any test asserting an absence, a guard, or a negative, the implementer reports its TDD RED or a recorded mutate-and-revert; the reviewer treats a missing demonstration as a finding. Tests that pass while proving nothing were the dominant defect class across the observed run.

### Delivery and integration

- **A PR ends in a named owner.** `finishing-a-development-branch` creates the PR and hands it to `pr-monitor`, or returns it to a caller that already owns monitoring. "PR is open" is not a terminal state.
- **Monitors escalate instead of overruling reviewers.** A monitor that suspects a finding is invalid takes it to the orchestrator or a high-effort reviewer with code evidence. Complying with a wrong finding and rebutting a right one are both real failures, and neither is a low-effort judgement.
- **Squash merges are never judged from commit ancestry**, which shows every branch commit as unmerged.
- **Concurrent slices that edit the same files are one PR**, however cleanly the outcomes divide. Sequential slices may revisit a file once the first has merged.
- **A dead-looking agent that owns external state gets that state checked** before a second owner is created.

### Testing and configuration

- **`testing-anti-patterns.md` became `writing-good-tests.md`** — shorter, and adds name-the-break, mirror assertions, change detectors, behavior-not-text, the rule that an absence assertion must exclude its own evidence, and a mutation check.
- **New optional `.toolbelt/worktree-policy.md`** for port ranges, sidecar containers, per-worktree data, and teardown, read by `using-git-worktrees` before it creates anything. Parallel lanes that each grab the default database, API, and web ports collide in ways that read as code bugs.
- **Bundled reviewer specialties now resolve.** They were only ever consulted in project config, so the bundled `code`, `spec`, and `ux` routes had no effect on `--reviewer-specialty` lookups. Precedence is project specialty, project role, bundled specialty, bundled role.

## v7.0.0 (2026-07-25)

The first Toolbelt release. Everything since the fork point, in one version — the
major bump marks the break, not a single change within it. Installs are not
compatible with the `superpowers`/`workstack-` names; see the migration table in
[docs/ADOPTING-IN-A-PROJECT.md](docs/ADOPTING-IN-A-PROJECT.md).

### Identity

- **Renamed the framework to Toolbelt.** Package, both plugin manifests, both marketplace manifests, the session-start hook, and every skill that named the framework. `using-superpowers` became `using-toolbelt`, and the bootstrap it injects now says "You have a toolbelt." The `workstack-*` skills lost their prefix — `workstack-delivery` is `delivery`, `workstack-quick-task` is `quick-task`, and so on — and `tests/workstack/` became `tests/toolbelt/`.
- **Rewrote CLAUDE.md and README for this fork.** CLAUDE.md was entirely upstream-contribution guidance — rejection rates, PR templates, which branch to target — all of it false here and all of it loaded into every session before anything else. It now covers how skills are structured, what must not be broken, the no-project-assumptions constraint, and the acceptance test. The `.github` issue and PR templates and `FUNDING.yml` are gone.
- **Dropped the telemetry beacon.** The brainstorming visual companion loaded its logo from `primeradiant.com` with the version string attached, which upstream documents as a usage beacon. A renamed fork should not be reporting Superpowers versions to anyone. Branding is local text now, the env-var opt-outs went with it, and the branding test asserts the inverse of what it used to: no remote asset references in the served HTML at all.
- **Removed the upstream-tracking apparatus.** The divergence allowlist, its checker script, `UPSTREAM-UPDATES.md`, and the tests that enforced them existed to keep a merge path open. There is no upstream remote and no plan to merge back.

### Harnesses

- **Dropped every harness except Claude Code and Codex.** Cursor, Kimi, OpenCode, Pi, and Antigravity lose their plugin manifests, install docs, tool-mapping references, hook configs, and test suites; the dead Gemini extension manifest and `GEMINI.md` go with them, and the Copilot CLI branch is out of the session-start hook. That is roughly 2,000 lines of support for platforms this fork does not use. `docs/porting-to-a-new-harness.md` still describes the hook contract if one gets added back.

### Delivery

- **A delivery pipeline for approved plans.** `delivery` takes an approved plan, selects one shippable slice, runs it through subagent-driven development, and hands the PR to `pr-monitor`, which owns it through CI, review providers, fix loops, and merge. `quick-task` is the small-change entry point: decision-complete work, one PR, a scratch mini-plan, no product shaping. `ux-gate` verifies changed user-visible surfaces by scripted capture rather than interactive browsing. `finishing-a-development-branch` gained a declared completion route so the pipeline can hand off to it without ambiguity.
- **Consolidated the pipeline down to its entry points.** The first pass shipped seven public skills — `workstack-start`, `-resume`, `-slice-gate`, `-spec-review`, and their reference docs. Those seams were plan bookkeeping the plan itself already carried, so they were folded into `delivery` and `quick-task`, taking about 680 lines with them.
- **PR monitoring can run in the background.** The orchestrator may start the next task while a monitor runs, when the work is independent and at most one PR is in flight. The monitor's return is always processed, and a merged PR rebases in-flight lanes before their final review.
- **Verification and UX capture are proportional to change risk.** A verification-scope ladder — focused tests while iterating, affected package suites at the task gate, one workspace run at the final gate, CI owns post-push regression — replaces running the full suite at every step. UX capture matrices are enumerated from the diff and the acceptance criteria instead of imposed wholesale by the plan.

### Skills

- **Subagents are routed by logical role from a session-start brief.** Two routing systems had been running side by side: core skills hard-coded "Subagent (general-purpose)" in six places while the delivery skills resolved logical roles through `resolve-agent`. Core skills now name a role, and `using-toolbelt` loads the routing brief before the first dispatch. `resolve-agent --brief` resolves every role in one call — harness, model, effort, per-role instructions, reviewer specialties. Reviewer independence would normally break under a single session-start call, since the author's model is not knowable then, so the brief emits a reviewer per author model and the rule stays fail-closed. The `operator` role is renamed `errand` and bounded to side work: it never edits repository files.
- **Nothing under `skills/` assumes a specific project.** The plugin installs globally, so hard-coded repo paths resolved nowhere in a consuming project. Scripts are referenced relative to their own skill directory, Linear is generalized to "the issue tracker", and per-project behavior comes from optional files in the consuming repo — `.toolbelt/agents.json`, `.toolbelt/pr-policy.md`, `docs/REVIEW-GUIDANCE.md`, `AGENTS.md`. `.toolbelt/` is also where scratch lands: `sdd/`, `quick/`, `brainstorm/`.
- **Split `writing-specs` out of `brainstorming` and removed `executing-plans`.** Spec writing and its document gate were a distinct entry condition buried inside brainstorming; they get their own skill and their own description. `executing-plans` overlapped with the delivery path and is gone.
- **Condensed the core skills.** `test-driven-development`, `systematic-debugging`, `receiving-code-review`, `dispatching-parallel-agents`, and `writing-skills` were written for models that needed the process restated three times. Roughly 1,200 lines of restatement removed; the forceful blocks — hard gates, entry gates, Red Flags tables, rationalization lists — are preserved verbatim, because that phrasing is what survives compaction. `subagent-driven-development`, `brainstorming`, `requesting-code-review`, `writing-plans`, and `verification-before-completion` got the same treatment.
