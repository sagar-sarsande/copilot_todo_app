# Agent Runtime Contract

This repository uses GitHub Copilot custom agents, prompts, skills, hooks, instructions, and MCP/external tools.

## Stage Gate Rule

No agent may proceed to a later stage unless the preceding stage has an approval file in `docs/checkpoints/`.

Required approval format:

```markdown
# Approval: <Stage>
- Status: approved | rejected | changes-requested
- Human: <name or identifier>
- Timestamp: <ISO-8601>
- Decision: <brief decision>
- Conditions: <optional conditions>
```

## Stage State

`docs/checkpoints/state.json` is the central machine-readable workflow summary. Valid stage statuses are `pending`, `in-review`, `approved`, `changes-requested`, `rejected`, and `blocked`. Approval Markdown files remain the detailed human evidence.

## Transient Error Handling

- Track each stage run in `docs/checkpoints/state.json` using `scripts/record-stage-run.ps1`.
- Start each stage run with a new GUID and log every attempt as `started`, then `succeeded` or `failed`.
- Classify failures before retrying. Retry only transient infrastructure errors such as a resumable session timeout, MCP connection failure, network timeout, or connection reset. Do not retry invalid input, permission denial, invalid commands, syntax errors, or other permanent failures.
- Allow at most 3 total attempts per run. After attempt 1 wait 5 seconds; after attempt 2 wait 15 seconds. Use the logger's `retryAllowed` and `waitSeconds` result before retrying.
- Resume from the failed step only; do not restart the entire workflow.
- Before retrying any side-effecting or destructive operation, inspect current state and reconcile whether the previous attempt succeeded. Never blindly repeat deletes, force-pushes, deploys, or create operations with uncertain outcomes.
- If all attempts fail, stop and report the stage/step, sanitized error, and attempt count. Do not retry permanent failures.
- These instructions cannot restart a Copilot CLI process that has terminated; they apply only when the agent or host can resume the same task.
- MCP HTTP tools apply their own method-specific policy: GET may retry transient transport/timeouts and 429/5xx; create POST may retry explicit 429 only. Do not repeat an ambiguous create operation at the agent layer without first checking whether it already succeeded.

Example stage logging:

```powershell
$runId = [guid]::NewGuid().ToString()
& .\scripts\record-stage-run.ps1 -Stage implementation -RunId $runId -Attempt 1 -Event started
# On transient failure, record -Event failed -Transient with ErrorType and ErrorMessage.
# Read retryAllowed and waitSeconds from the JSON result; if allowed, wait, record the next attempt as started, and retry only the failed step.
# On permanent failure, omit -Transient. On success, record -Event succeeded.
```

## Agent Selection

- `sdlc-orchestrator`: controls stage order and approvals.
- `requirements-agent`: clarifies and writes requirements.
- `architecture-agent`: proposes architecture and data flow.
- `design-review-agent`: identifies risks and updates design decisions.
- `planning-agent`: creates a dependency-ordered implementation plan.
- `implementation-agent`: makes approved code changes only.
- `code-review-agent`: performs the repository review checklist.
- `verify-agent`: runs tests and captures evidence.
- `pr-agent`: creates a draft PR after verification approval.

## Subagent Isolation

Each stage agent owns only its stage artifact and may read prior approved artifacts. The orchestrator owns checkpoint validation and stage transitions.
