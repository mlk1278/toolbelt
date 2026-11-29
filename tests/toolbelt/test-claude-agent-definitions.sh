#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

python3 - "$repo_root" <<'PY'
from pathlib import Path
import json
import re
import sys

root = Path(sys.argv[1])
expected = {
    "opus-5-5-low": ("Claude Opus 5.5 on low effort.", "claude-opus-5-5", "low"),
    "opus-5-5-medium": ("Claude Opus 5.5 on medium effort.", "claude-opus-5-5", "medium"),
    "opus-5-5-high": ("Claude Opus 5.5 on high effort.", "claude-opus-5-5", "high"),
    "fable-5-2-low": ("Claude Fable 5.2 on low effort.", "claude-fable-5-2", "low"),
    "fable-5-2-medium": ("Claude Fable 5.2 on medium effort.", "claude-fable-5-2", "medium"),
    "fable-5-2-high": ("Claude Fable 5.2 on high effort.", "claude-fable-5-2", "high"),
    "fable-5-2-xhigh": ("Claude Fable 5.2 on xhigh effort.", "claude-fable-5-2", "xhigh"),
    "sonnet-5-5-low": ("Claude Sonnet 5.5 on low effort.", "claude-sonnet-5-5", "low"),
    "sonnet-5-5-medium": ("Claude Sonnet 5.5 on medium effort.", "claude-sonnet-5-5", "medium"),
    "sonnet-5-5-high": ("Claude Sonnet 5.5 on high effort.", "claude-sonnet-5-5", "high"),
    "sonnet-5-5-xhigh": ("Claude Sonnet 5.5 on xhigh effort.", "claude-sonnet-5-5", "xhigh"),
    "haiku-5-5-medium": ("Claude Haiku 5.5 on medium effort.", "claude-haiku-5-5", "medium"),
    "haiku-5-5-high": ("Claude Haiku 5.5 on high effort.", "claude-haiku-5-5", "high"),
    "haiku-5-5-xhigh": ("Claude Haiku 5.5 on xhigh effort.", "claude-haiku-5-5", "xhigh"),
}

# The implementer tier compacts at 300K so one long fix never re-reads a near-1M context on every call.
extra_fields = {"opus-5-5-high": {"autoCompactWindow": "300000"}}

# Keep Claude agents under .claude-plugin/agents/ so Antigravity does not ingest them from root agents/.
root_agent_dir = root / "agents"
if root_agent_dir.exists() and list(root_agent_dir.glob("*.md")):
    raise SystemExit("not ok - root agents/ must not contain Claude agent definitions")

agent_dir = root / ".claude-plugin" / "agents"
actual_files = {path.stem for path in agent_dir.glob("*.md")} if agent_dir.exists() else set()
if actual_files != set(expected):
    raise SystemExit(
        f"not ok - agent files\nexpected: {sorted(expected)}\nactual: {sorted(actual_files)}"
    )

manifest = json.loads((root / ".claude-plugin" / "plugin.json").read_text())
expected_manifest_agents = sorted(f"./.claude-plugin/agents/{name}.md" for name in expected)
if manifest.get("agents") != expected_manifest_agents:
    raise SystemExit(
        f"not ok - .claude-plugin/plugin.json agents\nexpected: {expected_manifest_agents}\nactual: {manifest.get('agents')}"
    )
print("ok - .claude-plugin/plugin.json declares all Claude agents")

for name, (description, model, effort) in expected.items():
    path = agent_dir / f"{name}.md"
    match = re.fullmatch(r"---\n(.*?)\n---\n?", path.read_text(), re.DOTALL)
    if not match:
        raise SystemExit(f"not ok - {name} has only YAML frontmatter")
    fields = {}
    for line in match.group(1).splitlines():
        key, separator, value = line.partition(": ")
        if not separator:
            raise SystemExit(f"not ok - {name} malformed frontmatter line: {line}")
        fields[key] = value
    wanted = {
        "name": name,
        "description": description,
        "model": model,
        "effort": effort,
        **extra_fields.get(name, {}),
    }
    if fields != wanted:
        raise SystemExit(f"not ok - {name}\nexpected: {wanted}\nactual: {fields}")
    print(f"ok - {name}")
PY

# A match means an obsolete model name survived. No match is the passing case.
# Any other grep status is a broken scan, and must not read as a pass.
scan_for_obsolete_models() {
  local failure=$1
  shift
  local status=0
  grep -rniE 'opus[ -]?4[.-]?8|opus-4-8|sonnet[ -]?4' "$@" >/dev/null || status=$?
  case "$status" in
    0)
      echo "not ok - $failure" >&2
      exit 1
      ;;
    1) ;;
    *)
      echo "not ok - scan for '$failure' failed, grep exited $status" >&2
      exit 1
      ;;
  esac
}

scan_for_obsolete_models "obsolete operational models remain" \
  "$repo_root/.claude-plugin" \
  "$repo_root/.codex-plugin" \
  "$repo_root/.antigravity-plugin" \
  "$repo_root/skills"
echo "ok - obsolete operational models are absent"

echo "PASS"
