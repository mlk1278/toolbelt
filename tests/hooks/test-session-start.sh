#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
HOOK_UNDER_TEST="$REPO_ROOT/hooks/session-start"
WRAPPER_UNDER_TEST="$REPO_ROOT/hooks/run-hook.cmd"

FAILURES=0
TEST_ROOT="$(mktemp -d)"

cleanup() {
    rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

pass() {
    echo "  [PASS] $1"
}

fail() {
    echo "  [FAIL] $1"
    FAILURES=$((FAILURES + 1))
}

make_home() {
    local name="$1"
    local home="$TEST_ROOT/$name/home"
    mkdir -p "$home"
    printf '%s\n' "$home"
}

assert_command_output() {
    local description="$1"
    local shape="$2"
    local contains="$3"
    local not_contains="$4"
    local home="$5"
    shift 5

    local output
    if ! output="$(env -i PATH="${PATH:-}" HOME="$home" "$@" 2>&1)"; then
        fail "$description"
        echo "    hook exited non-zero"
        echo "$output" | sed 's/^/      /'
        return
    fi

    if printf '%s' "$output" | \
        EXPECT_SHAPE="$shape" \
        EXPECT_CONTAINS="$contains" \
        EXPECT_NOT_CONTAINS="$not_contains" \
        node -e '
const fs = require("fs");

const input = fs.readFileSync(0, "utf8");
let payload;
try {
  payload = JSON.parse(input);
} catch (error) {
  console.error(`invalid JSON: ${error.message}`);
  process.exit(1);
}

function hasOwn(object, key) {
  return Object.prototype.hasOwnProperty.call(object, key);
}

function fail(message) {
  console.error(message);
  process.exit(1);
}

const shape = process.env.EXPECT_SHAPE;
let context;

if (shape === "nested") {
  if (!hasOwn(payload, "hookSpecificOutput")) {
    fail("missing hookSpecificOutput");
  }
  if (hasOwn(payload, "additional_context") || hasOwn(payload, "additionalContext")) {
    fail("nested output also included a top-level context field");
  }
  const hookOutput = payload.hookSpecificOutput;
  if (!hookOutput || typeof hookOutput !== "object" || Array.isArray(hookOutput)) {
    fail("hookSpecificOutput is not an object");
  }
  if (hookOutput.hookEventName !== "SessionStart") {
    fail(`unexpected hookEventName: ${hookOutput.hookEventName}`);
  }
  context = hookOutput.additionalContext;
} else if (shape === "sdk") {
  if (hasOwn(payload, "hookSpecificOutput") || hasOwn(payload, "injectSteps")) {
    fail("sdk output included harness-specific wrapper");
  }
  if (!hasOwn(payload, "additionalContext")) {
    fail("sdk output missing additionalContext");
  }
  if (hasOwn(payload, "additional_context")) {
    fail("sdk output included additional_context");
  }
  context = payload.additionalContext;
} else if (shape === "antigravity") {
  if (hasOwn(payload, "hookSpecificOutput") || hasOwn(payload, "additionalContext") || hasOwn(payload, "additional_context")) {
    fail("antigravity output included non-antigravity fields");
  }
  if (!Array.isArray(payload.injectSteps) || payload.injectSteps.length !== 1) {
    fail("antigravity output missing single injectSteps entry");
  }
  const step = payload.injectSteps[0];
  if (!step || typeof step !== "object" || !step.systemMessage || typeof step.systemMessage.systemMessage !== "string") {
    fail("antigravity injectSteps[0] missing nested systemMessage.systemMessage");
  }
  context = step.systemMessage.systemMessage;
} else {
  fail(`unknown expected shape: ${shape}`);
}

if (typeof context !== "string" || context.trim() === "") {
  fail("injected context was empty");
}

const expectedText = process.env.EXPECT_CONTAINS || "";
if (expectedText && !context.includes(expectedText)) {
  fail(`context did not contain expected text: ${expectedText}`);
}

const forbiddenTexts = (process.env.EXPECT_NOT_CONTAINS || "")
  .split("\u001f")
  .filter(Boolean);
for (const forbiddenText of forbiddenTexts) {
  if (context.includes(forbiddenText)) {
    fail(`context contained forbidden text: ${forbiddenText}`);
  }
}
'; then
        pass "$description"
    else
        fail "$description"
        echo "    output:"
        echo "$output" | sed 's/^/      /'
    fi
}

echo "SessionStart hook output tests"

claude_home="$(make_home claude-code)"
assert_command_output \
    "Claude Code emits nested SessionStart additionalContext" \
    "nested" \
    "" \
    "" \
    "$claude_home" \
    CLAUDE_PLUGIN_ROOT="$REPO_ROOT" \
    bash "$HOOK_UNDER_TEST"

wrapper_home="$(make_home run-hook-wrapper)"
assert_command_output \
    "run-hook.cmd wrapper dispatches to the named session-start script" \
    "nested" \
    "" \
    "" \
    "$wrapper_home" \
    CLAUDE_PLUGIN_ROOT="$REPO_ROOT" \
    bash "$WRAPPER_UNDER_TEST" session-start

codex_home="$(make_home codex)"
assert_command_output \
    "Codex emits top-level additionalContext only" \
    "sdk" \
    "" \
    "" \
    "$codex_home" \
    bash "$HOOK_UNDER_TEST"

agy_home="$(make_home antigravity)"
assert_command_output \
    "Antigravity emits injectSteps systemMessage with file-read skill instruction" \
    "antigravity" \
    "file-read tool" \
    "use the 'Skill' tool" \
    "$agy_home" \
    PLUGIN_ROOT="$REPO_ROOT" \
    bash "$HOOK_UNDER_TEST"

agy_precedence_home="$(make_home antigravity-precedence)"
assert_command_output \
    "Antigravity PLUGIN_ROOT takes precedence over inherited CLAUDE_PLUGIN_ROOT" \
    "antigravity" \
    "## The Rule" \
    "use the 'Skill' tool" \
    "$agy_precedence_home" \
    PLUGIN_ROOT="$REPO_ROOT" \
    CLAUDE_PLUGIN_ROOT="$REPO_ROOT" \
    bash "$HOOK_UNDER_TEST"

agy_stdin_home="$(make_home antigravity-stdin)"
assert_command_output \
    "Antigravity camelCase stdin triggers injectSteps even without PLUGIN_ROOT" \
    "antigravity" \
    "## The Rule" \
    "use the 'Skill' tool" \
    "$agy_stdin_home" \
    bash -c 'printf "%s" "{\"conversationId\":\"conv-1\",\"hookEventName\":\"SessionStart\",\"cwd\":\"/tmp\"}" | bash "$0"' "$HOOK_UNDER_TEST"

agy_wrapper_home="$(make_home antigravity-wrapper)"
assert_command_output \
    "run-hook.cmd wrapper dispatches to session-start in Antigravity mode" \
    "antigravity" \
    "## The Rule" \
    "use the 'Skill' tool" \
    "$agy_wrapper_home" \
    PLUGIN_ROOT="$REPO_ROOT" \
    bash "$WRAPPER_UNDER_TEST" session-start

compact_home="$(make_home compact)"
assert_command_output \
    "SessionStart on compact injects a pointer, not the full skill" \
    "nested" \
    "Context was just compacted" \
    "## The Rule" \
    "$compact_home" \
    bash -c 'printf "%s" "{\"source\":\"compact\",\"session_id\":\"x\"}" | CLAUDE_PLUGIN_ROOT="$0" bash "$1"' "$REPO_ROOT" "$HOOK_UNDER_TEST"

startup_home="$(make_home startup)"
assert_command_output \
    "SessionStart on startup injects the full skill" \
    "nested" \
    "## The Rule" \
    "Context was just compacted" \
    "$startup_home" \
    bash -c 'printf "%s" "{\"source\":\"startup\"}" | CLAUDE_PLUGIN_ROOT="$0" bash "$1"' "$REPO_ROOT" "$HOOK_UNDER_TEST"

# The "superpowers" literals below are deliberately legacy: they are the
# pre-rename custom-skill directory and the warning text the hook used to emit
# for it. This asserts that warning never comes back.
legacy_home="$(make_home legacy-warning-removed)"
mkdir -p "$legacy_home/.config/superpowers/skills"
assert_command_output \
    "SessionStart omits obsolete legacy custom-skill warning" \
    "nested" \
    "" \
    "Superpowers now uses"$'\037'"~/.config/superpowers/skills"$'\037'"~/.claude/skills"$'\037'"legacy" \
    "$legacy_home" \
    CLAUDE_PLUGIN_ROOT="$REPO_ROOT" \
    bash "$HOOK_UNDER_TEST"

if [[ "$FAILURES" -gt 0 ]]; then
    echo "STATUS: FAILED ($FAILURES failure(s))"
    exit 1
fi

echo "STATUS: PASSED"
