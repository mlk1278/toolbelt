#!/usr/bin/env bash
#
# Word-count ceilings, repo-wide.
#
# Prints every count and fails on the first file over its ceiling.
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)

ceilings=(
  "skills/using-toolbelt/SKILL.md:290"
  "skills/verification-before-completion/SKILL.md:220"
  "skills/receiving-code-review/SKILL.md:345"
  "skills/middle-ground/SKILL.md:450"
  "skills/writing-skills/SKILL.md:990"
  "skills/writing-skills/testing-skills-with-subagents.md:540"
  "skills/systematic-debugging/SKILL.md:340"
  "skills/test-driven-development/SKILL.md:500"
  "skills/brainstorming/SKILL.md:630"
  "skills/finishing-a-development-branch/SKILL.md:520"
  "skills/using-git-worktrees/SKILL.md:630"
  "skills/requesting-code-review/SKILL.md:195"
  "skills/requesting-code-review/code-reviewer.md:640"
  "skills/interactive-design/SKILL.md:957"
  "skills/interactive-design/iteration-mode.md:255"
  "skills/writing-plans/SKILL.md:1820"
  "skills/ux-review/SKILL.md:630"
  "skills/ux-review/matrix.md:1660"
  "skills/ux-review/reviewer-prompt.md:900"
  "skills/writing-specs/SKILL.md:745"
  "skills/delivery/SKILL.md:1235"
  "skills/delivery/branch-lifecycle.md:385"
  "skills/delivery/implementer-prompt.md:1010"
  "skills/pr-monitor/SKILL.md:770"
  "skills/agent-routing/SKILL.md:945"
  "skills/configure-routing/SKILL.md:786"
  "skills/unslop/SKILL.md:1270"
  "skills/quorum/SKILL.md:820"
  "skills/reflect/SKILL.md:500"
  "skills/quick-task/SKILL.md:244"
  "skills/typescript-best-practices/SKILL.md:540"
  "skills/typescript-best-practices/references/patterns.md:720"
  "skills/test-driven-development/writing-good-tests.md:530"
  "skills/using-toolbelt/references/codex-tools.md:210"
  "skills/using-toolbelt/references/antigravity-tools.md:300"
  "skills/quick-task/mini-plan-example.md:120"
  "skills/agent-routing/routing/claude.md:260"
  "skills/agent-routing/routing/codex.md:240"
  "skills/agent-routing/routing/antigravity.md:235"
  "skills/brainstorming/visual-companion.md:590"
  "skills/systematic-debugging/root-cause-tracing.md:150"
  "skills/systematic-debugging/condition-based-waiting.md:140"
  "docs/WORKFLOW.md:320"
)

for entry in "${ceilings[@]}"; do
  optional=0
  if [[ "$entry" == *:optional ]]; then
    optional=1
    entry=${entry%:optional}
  fi
  path=${entry%:*}
  ceiling=${entry##*:}
  file="$repo_root/$path"

  if [ ! -f "$file" ]; then
    if [[ "$optional" -eq 1 ]]; then
      echo "skip - $path (absent)"
      continue
    fi
    echo "not ok - $path missing" >&2
    exit 1
  fi

  count=$(wc -w <"$file")
  echo "$count/$ceiling $path"

  if [[ "$count" -gt "$ceiling" ]]; then
    echo "not ok - $path exceeds ceiling" >&2
    exit 1
  fi
done
