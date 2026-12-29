# Agentic SDLC Workflow

## Stage Sequence

1. Requirements: clarify and document the user story.
2. Architecture: propose components, diagram, choices, and data flow.
3. Design Review: perform independent risk and gap review.
4. Implementation Planning: create dependency-ordered tasks.
5. Implementation: implement approved tasks.
6. Review: check correctness, security, errors, tests, clarity, DRY, and dependencies.
7. Verify: run tests and validate output documentation.
8. PR: generate the required PR description and create a draft PR.

Each stage stops at a human checkpoint.

## Start

Use the `sdlc-orchestrator` agent or run `/start-agentic-sdlc` in Copilot Chat with a Jira issue key or requirement source.

## Approve

Use `/record-hitl-approval` or the approval script. The approval must contain `Status: approved` and a human identifier.

## External Integrations

- Jira project: configured through `JIRA_PROJECT_KEY` in `.env`
- Confluence parent page: configured through `CONFLUENCE_PARENT_PAGE_ID` in `.env`
- PR behavior: draft only until a separate human approval marks it ready.

Credentials belong in environment variables, not in repository files.

## External Operations

Use the tools declared in root `mcp.json`:

- `agentic-sdlc` for Jira, Confluence, and workflow state.
- `github` for repository and pull request operations.
- `playwright` for browser verification.

Jira and Confluence writes require explicit HITL approval. GitHub draft PR creation requires verify and PR approvals.
