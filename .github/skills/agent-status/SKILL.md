---
name: agent-status
description: "Show the current Agentic SDLC stage and approval status for every workflow stage."
argument-hint: ""
user-invocable: true
disable-model-invocation: true
---

# Agent Status

Run the repository status script:

```powershell
.\scripts\agent-status.ps1
```

Report the current stage and each workflow stage's status and approval status. Do not modify workflow state or create approvals.
