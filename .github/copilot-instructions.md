# Agentic SDLC Repository Instructions

## Mandatory Workflow

Every feature or change follows these eight stages:

1. Requirements
2. Architecture
3. Design Review
4. Implementation Planning
5. Implementation
6. Review
7. Verify
8. Pull Request

A stage must produce a checkpoint artifact under `docs/checkpoints/` and stop for explicit human approval before the next stage. Never merge, create a ready PR, or treat an implementation as complete without approval.

## Human-in-the-loop Rules

- For every new or ambiguous requirements stage, ask at least 2 and no more than 4 focused clarifying questions before writing or updating requirements.
- Wait for the clarification answers or an explicit instruction to proceed using assumptions before requesting requirements approval.
- Present assumptions and unresolved decisions explicitly.
- Never infer a Jira project, Confluence page, repository, branch, or secret.
- Never commit secrets or credentials.
- Never create a ready or mergeable PR without approval.
- A draft PR is permitted only after human approval of verification.
- Preserve stage evidence and test output.

## Artifact Contracts

- `docs/requirements.md`
- `docs/architecture.md`
- `docs/design-review.md`
- `docs/impl-plan.md`
- `docs/checkpoints/` with one approval record per completed stage
- `docs/test-evidence.md`
- `docs/pr-description.md`

## External Tools

Use Jira for requirement and implementation ticket synchronization, Confluence for project documentation, and GitHub for draft PR creation and review. If credentials or endpoints are unavailable, continue with local artifacts and mark the integration as blocked rather than fabricating success.

## Error Handling

- Treat missing Jira, Confluence, or GitHub configuration as a blocked integration.
- Do not invent ticket IDs, page IDs, API results, or test results.
- On API failure, report HTTP status, endpoint category, retryability, and remediation.
- Handle missing files, empty repositories, and Not Found responses with explicit fallback behavior.

## Verification

Run the narrowest relevant tests first, then the complete applicable suite. Record commands and outcomes in `docs/test-evidence.md`. Do not claim verification without output.
