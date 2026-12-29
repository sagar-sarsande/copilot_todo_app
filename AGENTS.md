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
