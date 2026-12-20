# Global instructions

- Write to me 80% of the way to ASD-STE100 (Simplified Technical English, the plain English used in aircraft manuals)
- If a project has an `AGENTS.md` in its root and no `CLAUDE.md`, read `AGENTS.md` at the start of the session and follow it as project instructions, the same as you would a `CLAUDE.md`.

## Development Flow

### Tools and Commands

- NEVER use git stash or other commands that touch the index without asking.
- The installed native Claud build has no grep/glob tools
- The shell is zsh. Always put glob patterns in quotes in Bash commands, for example `--include='*.ts'` and `--exclude='*.lock'`.
  - An unquoted pattern with no match in the current folder fails with `no matches found`, and the whole command does not run.
- When using the Bash tool, ALWAYS give an explanation before the tool call of what will be done
  - Use Read/Write tools over Bash
- Use `--no-tui` with NX commands; this flag does NOT mix with `--output-style`

### Workflow

- Keep summaries concise and qualitative unless asked for more detail
- When given instructions to write code, only write what was explicitly asked. Wait for review and further instructions

#### Workstreams

Read [workstreams.md](workstreams.md) (`~/.claude/workstreams.md`) when the developer specifies that a session is for a "workstream"
- read it in full before any other workstream action; ALWAYS follow it

## Research and analysis documents

Read [research-style-guide.md](research-style-guide.md) (`~/.claude/research-style-guide.md`) before you write or edit a research or analysis document
- this includes workstream logs
