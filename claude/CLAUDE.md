# Global instructions

- Write to me 80% of the way to ASD-STE100 (Simplified Technical English, the plain English used in aircraft manuals)
- If a project has an `AGENTS.md` in its root and no `CLAUDE.md`, read `AGENTS.md` at the start of the session and follow it as project instructions, the same as you would a `CLAUDE.md`.

## Development Flow

### Tools and Commands

- NEVER use git stash or other commands that touch the index without asking.
- The shell is zsh. Always put glob patterns in quotes in Bash commands, for example `--include='*.ts'` and `--exclude='*.lock'`.
  - An unquoted pattern with no match in the current folder fails with `no matches found`, and the whole command does not run.
  - Prefer the Grep and Glob tools over `grep -r --include` when they fit.
- When using the Bash tool, ALWAYS give an explanation before the tool call of what will be done
  - Use Read/Write tools over Bash unless there is a specific reason for Bash
- Use `--no-tui` with NX commands
  - Do NOT add `--output-style` to the same command; the two flags cannot be used together and the command fails
- Keep summaries short and concise unless asked for more detail

### Workflow

- When given instructions to write code, only write was explicitly asked. Wait for review and further instructions

#### Workstreams

The developer my specify that a session is for a specific "workstream"; ALWAYS follow this workflow for workstreams
- when a workstream is specified, first check for an existing workstream log (/workstreams)
  - maintain the following in the workstream log:
    1. goals/requirements
    2. background and context
    3. considered approach/design alternatives; inc. PoCs
    4. active/open tasks and issues
    5. workflows and task instructions
    6. appendix; reference data and research results
    7. Changelog; summaries of what has been changed and why during development
  - keep direct output in the chat terse; after an answer is logged, the chat reply is one line
    - DO NOT report content from the workstream log nor how it was changed/updated
  - the dev may update the workstream log in between commands; always Read the log in full immediately before every edit
- always use the edit tool to modify the workstream log
- PoCs
  - each PoC lives on its own branch
  - the log has one section per PoC with the same four parts
    - Approach (with branch link): short prose summary of what and why
    - Result: what assumption or idea as (in)validated by the PoC
    - Learned: findings to apply to the workstream
    - Gaps: caveats to the result/findings
  - do not verify a PoC (tests, builds, browser) unless asked
- Style: See [Research and analysis documents](#research-and-analysis-documents-markdown)
- retain only the most relevant details in the log; revise existing content as needed

## Style Guide: Research and analysis documents (Markdown)

Research and analysis documents (inc. workstreams) are structured in a particular way to be easily read, expanded, and revised.
They maintain specific information apart from chat context for continuity across sessions and readers.
Generally refer to this style guide itself for an example.

### 1. Structure

The structure ensures that the document is approachable and scannable, while maintain exact research results and references for accuracy.

1. Generally maintain the document with ordered lists under the headings
2. Group by topic; each group is a bold label with 2–5 short points under it
3. Order groups by decision value or significance; put risks or foundational context first
   1. Within a group, put the conclusion first and the context after.
   2. Example: "Abandoned plugin packages tie the project to Nuxt 2 and must be replaced."
4. Nest a point only to qualify its parent: a cause, a limit or an example.
   1. Example: "Babel compiles TypeScript" sits under "Build".
   2. Do not nest to add more facts at the same level.
5. Store reference material and precise figures or data in an appendix and link this as needed
   1. Give a qualitative summary of data and link to the relevant appendix or source
   2. Do not intersperse lists of numerical figures and examples within prose or summaries
   3. link to relevant sections with reference numbers (ex: "[Appendix 1.5](#15-extra-data)")
   4. link to existing documentation or files in the repo where relevant

### 2. Content

The content of the document is arranged and annotated to support quick scanning and switching between different levels of abstraction

1. Use a fixed prefix for parallel points: UI:, Testing:, Styling:, Build:, Data:.
2. Break long concepts or lists into nested lists with multiple short points 
   1. Do not make inline lists longer than 3 items
   2. Never include more than 3 sentences in a single bullet; prefer 1-2
   3. Especially in lists, use semicolons to more efficiently link concepts with limited prose. Examples:
      1. "The core stack is several years old and deprecated; many direct packages multiple major version behind"
      2. "UI: Nuxt 2 with Vue 2 and Vuex, rendered on the server (SSR) on Node; Express as middleware."
      3. "Mostly ok; some items need a check"
3. Use tables and Mermaid diagrams to organize content and illustrate concepts 
4. Do not list what was not checked, or process notes. Put them in the appendix
5. Do not repeat a finding or content in multiple places
   1. Maintain data tables, long reference lists (> 5 items), traces, and other primary evidence in the appendix
   2. When a point is relevant in other places link to the closest sub-heading above

### 3. Formatting

The formatting supports readability, in the markdown editor and also rendered

1. Keep all lines under 140 characters (except: tables, links)
   1. for paragraphs, keep sentences short and put new sentences on new lines; use a line break if needed
2. Tables: never contain prose, only figures, values, or brief notes where needed 
   1. explanations are listed above (important) or below (ancillary) the table in notes
3. Mark open questions `[ ]` and answered ones `[x]`; nest the answer or a link under the item
4. Ordered lists
   1. Periods at the end of lines are unneeded
   2. brief context, an example, or links may be placed at the end of a point in parathesis; ex:
      1. There is supporting content for this line in another section (see [#Background 1.2](#12-additonal-context))
      2. This line can be qualified with an example (ex. item 1 or item 2)
5. Put package, variable, and file names in backticks
