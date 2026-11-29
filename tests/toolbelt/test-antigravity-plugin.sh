#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

python3 - "$repo_root" <<'PY'
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
manifest_path = root / ".antigravity-plugin" / "plugin.json"
hooks_path = root / "hooks.json"
pkg = json.loads((root / "package.json").read_text())

if not manifest_path.is_file():
    raise SystemExit("not ok - missing .antigravity-plugin/plugin.json")
manifest = json.loads(manifest_path.read_text())

assert manifest.get("name") == "toolbelt", f"unexpected name: {manifest.get('name')}"
assert manifest.get("version") == pkg["version"], (
    f"version mismatch: {manifest.get('version')} != {pkg['version']}"
)
logo = manifest.get("logo")
assert isinstance(logo, str) and (root / logo).is_file(), f"missing logo asset: {logo}"
print("ok - .antigravity-plugin/plugin.json metadata and version match package.json")

version_bump = json.loads((root / ".version-bump.json").read_text())
tracked = {(entry["path"], entry["field"]) for entry in version_bump.get("files", [])}
assert (".antigravity-plugin/plugin.json", "version") in tracked, (
    ".antigravity-plugin/plugin.json not registered in .version-bump.json"
)
print("ok - .antigravity-plugin/plugin.json registered in .version-bump.json")

if not hooks_path.is_file():
    raise SystemExit("not ok - missing root hooks.json")
hooks = json.loads(hooks_path.read_text())
group = hooks.get("toolbelt")
assert isinstance(group, dict), "hooks.json missing top-level toolbelt group"
session_start = group.get("SessionStart")
assert isinstance(session_start, list) and len(session_start) == 2, (
    f"unexpected SessionStart handlers: {session_start}"
)
for handler in session_start:
    assert handler.get("type") == "command", f"unexpected handler type: {handler}"
    cmd = handler.get("command", "")
    assert cmd.startswith("./hooks/"), f"hook command must be relative to plugin root: {cmd}"
print("ok - root hooks.json defines flat Antigravity SessionStart handlers")

root_agents = root / "agents"
assert not (root_agents.exists() and list(root_agents.glob("*.md"))), (
    "root agents/ must not exist with agent files (Claude agents belong under .claude-plugin/agents/)"
)
print("ok - root agents/ is absent so Claude agents cannot leak into Antigravity")
PY

if command -v agy >/dev/null 2>&1; then
  expected_skills=$(find "$repo_root/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')
  validate_json=$(agy plugin validate --json "$repo_root")
  python3 - "$validate_json" "$expected_skills" <<'PY'
import json
import sys

report = json.loads(sys.argv[1])
expected_skills = int(sys.argv[2])
assert report["manifest"] == ".antigravity-plugin/plugin.json", f"wrong manifest: {report['manifest']}"
comps = report["components"]
assert comps["agents"] == 0, f"expected 0 agents, got {comps['agents']}"
assert comps["hooks"] == 1, f"expected 1 hook group, got {comps['hooks']}"
assert comps["skills"] == expected_skills, f"expected {expected_skills} skills, got {comps['skills']}"

allowed_multi_tool_warnings = {"AGENTS.md", "hooks/hooks.json"}
bad = [
    f for f in report.get("findings", [])
    if f["severity"] == "error"
    or (f["severity"] == "warning" and f.get("file") not in allowed_multi_tool_warnings)
]
assert not bad, f"unexpected agy plugin validate findings: {bad}"
print(f"ok - agy plugin validate passes ({comps['skills']} skills, 0 agents, 1 hook group)")
PY

  HOME="$tmp/home" agy plugin install "$repo_root" >/dev/null
  list_json=$(HOME="$tmp/home" agy plugin list --json)
  python3 - "$list_json" "$expected_skills" <<'PY'
import json
import sys

plugins = json.loads(sys.argv[1])
expected_skills = int(sys.argv[2])
toolbelt = [p for p in plugins if p.get("name") == "toolbelt"]
assert len(toolbelt) == 1, f"expected 1 installed toolbelt plugin, got {plugins}"
entry = toolbelt[0]
assert entry.get("source") == "antigravity", f"expected native antigravity source, got {entry.get('source')}"
assert not entry.get("agents"), f"expected no agents installed, got {entry.get('agents')}"
assert len(entry.get("skills", [])) == expected_skills, (
    f"expected {expected_skills} installed skills, got {len(entry.get('skills', []))}"
)
assert entry.get("hooks") == ["toolbelt"], f"expected ['toolbelt'] hooks, got {entry.get('hooks')}"
print(f"ok - isolated agy plugin install loads native plugin ({expected_skills} skills, 0 agents, 1 hook)")
PY
else
  echo "skip - agy CLI not installed; skipped live agy plugin validate/install checks"
fi

echo "PASS"
