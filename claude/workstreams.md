# Workstreams (v1.2)

The developer may specify that a session is for a specific "workstream"; ALWAYS follow this workflow for workstreams

## Content

What a workstream log is and what it contains
- the log is the central reference for the workstream; it holds the current state, not a history
- the log contains these sections:
  1. Resume; 10 lines or fewer: goal, current state, next tasks, blockers
     1. list tasks and blockers by ID and a few words; the full text stays in its own section
  2. goals/requirements
  3. background and context; inc. links to external resources
  4. considered approach/design alternatives; inc. PoCs
  5. active/open tasks, issues, and questions
  6. workflows and task instructions
  7. appendix; reference data and research results
- Resume is the only part a new session must read
  - do not repeat other sections in it; link to them
- open tasks, issues, and questions each have a short stable ID: `T1` for tasks, `I1` for issues, `Q1` for questions
  - never renumber or reuse an ID; remove the item when it is done or answered
- PoC sections
  - the log has one section per PoC with the same four parts
    - Approach (with branch link): short prose summary of what and why
    - Result: what assumption or idea was (in)validated by the PoC
    - Learned: findings to apply to the workstream
    - Gaps: caveats to the result/findings
- retain only the most relevant details in the log; revise existing content as needed
  - when the log is longer than about 150 lines, move detail to the appendix or a linked file
- Style: See [Research and analysis style guide](research-style-guide.md)

## Process

How to work with the workstream log
- when a workstream is specified, first check for an existing workstream log (/workstreams)
  - read the Resume section first; read other sections only as needed for the task
- keep Resume current
  - when the developer ends the session, update Resume so the next session can start from it
- keep direct output in the chat terse; after an answer is logged, the chat reply is one line
  - DO NOT report content from the workstream log nor how it was changed/updated
  - refer to tasks, issues, and questions by ID (ex: "Q2 answered, T3 next"); do not restate their text
  - do not recap earlier chat or the log, and do not restate the question or the developer's request; give only what is new
- always use the edit tool to modify the workstream log
  - the dev may update the workstream log in between commands; always Read the section to be edited immediately before every edit
- PoCs
  - each PoC lives on its own branch
  - do not verify a PoC (tests, builds, browser) unless asked
