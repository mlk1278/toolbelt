## Loading skills

Antigravity has no `Skill` tool. Read a skill's `SKILL.md` with `read_file` (or `view_file` in Antigravity App/IDE) using the exact path listed under Available skills.

## Tool mapping

| Skill action | Antigravity tool |
|---|---|
| Read a file | `read_file` (App/IDE: `view_file`) |
| Create or write a file | `write_file` (App/IDE: `write_to_file`) |
| Edit a file | `edit_file` (App/IDE: `replace_file_content`, `multi_replace_file_content`) |
| Search files or text | `run_command` (App/IDE: `grep_search`, `find_by_name`, `list_dir`) |
| Run shell commands | `run_command`; track background jobs with `manage_task` |
| Track checklist items | `update_steps` |
| Ask clarifying questions | `ask_question` |
| Web research | `search_web` |
| Wait on a timer | `schedule` (do not shell out to `sleep`) |

## Subagent dispatch

- **Native subagents**: `invoke_subagent` with built-in types (`self`, `research`, `browser`) or `define_subagent`, plus `send_message` and `manage_subagents`. `invoke_subagent` accepts only coarse model tiers (`inherit`, `pro`, `flash`, `flash_lite`) and `Workspace` (`inherit`, `branch`, `share`). Subagents wake you reactively on completion; do not poll in a loop.
- **Exact model, effort, or other-harness dispatch**: When `delegate_task` is available in your session, call `orchestrator_capabilities` once per thread and pass `target.providerInstanceId`, `target.model`, `target.options` (for example `thought_level`), and `isolation: "worktree"` when isolated. Otherwise use AGX for other harnesses, or `agy -p --model ... --effort ...`, `claude -p`, or `codex exec` when AGX is absent.
- **Background transcripts**: Antigravity writes conversation logs to `<appDataDir>/brain/<conversation-id>/.system_generated/logs/transcript.jsonl`. Pass that path or the conversation id to `stall-watch` when monitoring external background agents.
