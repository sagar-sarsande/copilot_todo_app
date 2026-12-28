---
description: "Record a human-in-the-loop approval decision for a workflow stage."
agent: "agent"
argument-hint: "stage | approved|rejected|changes-requested | optional decision"
tools: [read, edit]
---
Record the human decision for the current workflow stage.

Use this input:

$ARGUMENTS

Write `docs/checkpoints/<stage>-approval.md` using the approval format in `AGENTS.md`. Do not claim approval unless the human explicitly provided it.
