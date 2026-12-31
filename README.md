# Copilot Todo App

This repository contains two connected but distinct parts:

- A minimal **Todo browser application** built with semantic HTML, custom CSS, and vanilla JavaScript.
- An **Agentic SDLC framework** for Copilot agents, MCP integrations, human approvals, checkpoints, verification, and draft pull requests.

The browser app runs locally from `src/index.html`; it has no frontend framework or backend Todo service. The Python FastMCP server under `mcp/` is separate integration infrastructure for Jira, Confluence, GitHub workflow tooling, and workflow state.

## Project Orientation

Use this guide to:

1. Understand and run the Todo application.
2. Find application, test, workflow, MCP, script, and documentation responsibilities.
3. Navigate the eight-stage Agentic SDLC and its approval gates.
4. Configure local integrations without committing credentials.
5. Validate repository configuration and inspect workflow status.
6. Distinguish implemented behavior from proposals, deferred work, and unresolved decisions.

Start with [the Todo application](#implemented-todo-behavior), [the repository map](#repository-folder-map), or [the eight-stage flow](#eight-stage-flow).

## Framework and Application Structure

### Todo application

The Todo UI is a static browser app:

- [`src/index.html`](src/index.html) provides the document, form, text label/input, Add Task button, task list, and script/style links.
- [`src/app.js`](src/app.js) implements task normalization, IDs, localStorage loading/saving, DOM rendering, add/delete events, and storage-failure fallback.
- [`src/styles.css`](src/styles.css) provides custom layout and responsive CSS.
- [`tests/app.test.js`](tests/app.test.js) covers task parsing, normalization, persistence, storage failures, and DOM add/delete behavior.
- [`package.json`](package.json) defines the private Node package and `npm test`.

There is no React, Vue, Angular, API server, or database for the Todo app in the current repository evidence.

### Agentic SDLC framework

The workflow layer is repository configuration and tooling:

- [`.github/agents/`](.github/agents/) contains stage agents and the orchestrator.
- [`.github/instructions/`](.github/instructions/), [`.github/prompts/`](.github/prompts/), [`.github/skills/`](.github/skills/), and [`.github/hooks/`](.github/hooks/) contain repository instructions and workflow behavior.
- [`mcp/server.py`](mcp/server.py) is a local Python FastMCP server. [`mcp.json`](mcp.json) registers it together with GitHub and Playwright MCP servers.
- [`scripts/`](scripts/) records approval/state/run outcomes and validates the HITL chain.
- [`docs/`](docs/) holds stage artifacts, setup guidance, templates, and checkpoint evidence.

The browser app and MCP server are separate runtimes and must not be presented as one application backend.

## Repository Folder Map

| Path | Responsibility |
|---|---|
| [`src/`](src/) | Static Todo HTML, CSS, and vanilla JavaScript implementation. |
| [`tests/`](tests/) | Node Todo tests and MCP/Python workflow tests. |
| [`mcp/`](mcp/) | Local FastMCP server, validation helpers, retry implementation, and MCP documentation. |
| [`scripts/`](scripts/) | Approval, stage-state, stage-run, status, hook, and checkpoint-validation scripts. |
| [`docs/`](docs/) | Requirements, architecture, design review, plan, review, verification, workflow, setup, and PR artifacts. |
| [`docs/checkpoints/`](docs/checkpoints/) | Stage approvals and the [`docs/checkpoints/state.json`](docs/checkpoints/state.json) machine-readable snapshot. |
| [`docs/templates/`](docs/templates/) | Reusable stage-document templates. |
| [`.github/`](.github/) | Copilot agents, prompts, instructions, skills, hooks, and repository-wide Copilot configuration. |
| [`mcp.json`](mcp.json) | MCP server registration for GitHub, Playwright, and the local Agentic SDLC server. |
| [`package.json`](package.json) | Node test command for the Todo application. |
| [`AGENTS.md`](AGENTS.md) | Agent runtime contract, stage isolation, retry policy, and attempt limits. |
| [`.env.example`](.env.example) | Template variable names for optional local MCP credentials. |

## Implemented Todo Behavior

The current source and tests establish the following behavior:

- Add a task by submitting the form with the Add Task button or Enter.
- Trim leading and trailing whitespace from task names.
- Reject blank or whitespace-only submissions.
- Clear the input and restore focus after a successful add.
- Render task names through `textContent`, so markup is treated as text rather than HTML.
- Delete only the task selected by its Delete button.
- Load valid tasks from browser `localStorage` under `copilotTodo.tasks.v1`.
- Save task arrays to the same key after add/delete operations.
- Ignore malformed JSON, invalid stored items, duplicate IDs, and incomplete records when loading.
- Continue running in memory when storage access or load/save throws.

The HTML uses a semantic `form`, `label`, `main`, and `ul`; the list is marked `aria-live="polite"`. Custom CSS includes visible `:focus-visible` styling and a small responsive layout. These are observable markup and styling facts, not a claim of formal accessibility conformance.

Evidence: [`src/index.html`](src/index.html), [`src/app.js`](src/app.js), [`src/styles.css`](src/styles.css), and [`tests/app.test.js`](tests/app.test.js).

## Status Model

Use these labels to classify repository statements:

| Label | Meaning |
|---|---|
| **Implemented** | Current source or tests verify the behavior. |
| **Approved proposal / target** | An approved artifact describes a target but source does not prove it is implemented. |
| **Deferred / out of scope** | Explicitly excluded from the current cycle or later redesign scope. |
| **Pending / blocked** | A checkpoint or workflow stage has not yet been approved or can proceed only after a gate. |
| **Unresolved** | A repository gap has no decided implementation. |

Workflow status is mutable. [`docs/checkpoints/state.json`](docs/checkpoints/state.json) and [approval checkpoints](docs/checkpoints/) are the evidence sources; use [`scripts/agent-status.ps1`](scripts/agent-status.ps1) to inspect status. The checked-in state is a snapshot, not a timeless guarantee.

## Implemented, Proposed, and Deferred Scope

The following earlier architecture statements are **approved proposal / target material**, not proof of current runtime behavior:

- The earlier README architecture described ephemeral state and default presentation.
- Current source instead uses `localStorage` with `copilotTodo.tasks.v1` and custom/responsive CSS.

These items are **deferred / out of scope** for the current application cycle unless separately approved:

- Task editing
- Task completion state
- Due dates
- Backend persistence
- LocalStorage redesign
- Advanced styling or redesign beyond the current CSS

The checked-in snapshot records requirements, architecture, design review, planning, and implementation as approved; review, verification, and PR remain pending. Inspect the live checkpoint state before relying on this snapshot.

## Eight-Stage Flow

The ordered workflow is:

1. **Requirements** — clarify and write [`docs/requirements.md`](docs/requirements.md). Human requirements approval is required.
2. **Architecture** — document components, technology choices, data flow, and Mermaid diagrams in [`docs/architecture.md`](docs/architecture.md). Human architecture approval is required.
3. **Design Review** — record findings and decisions in [`docs/design-review.md`](docs/design-review.md). Human design-review approval is required.
4. **Implementation Planning** — produce dependency-ordered tasks in [`docs/impl-plan.md`](docs/impl-plan.md). Human planning approval is required.
5. **Implementation** — make only approved source/documentation changes. A separate human implementation approval is required.
6. **Review** — inspect correctness, security, clarity, test evidence, dependencies, and scope in [`docs/code-review.md`](docs/code-review.md). Human review approval is required.
7. **Verify** — run tests and capture evidence in [`docs/test-evidence.md`](docs/test-evidence.md). Human verification approval is required.
8. **PR** — prepare [`docs/pr-description.md`](docs/pr-description.md). PR behavior is draft-only and requires the documented PR approval process.

The [SDLC orchestrator](.github/agents/) coordinates stage order. Stage agents own their artifacts and must not advance on their own. Each human approval is a Markdown checkpoint under [`docs/checkpoints/`](docs/checkpoints/).

Approval and commit confirmation are separate: an approved stage does not itself authorize a commit. If a commit is authorized, it is stage-scoped. Declining commit confirmation pauses progression. GitHub operations remain external and must not be described as successful without a returned URL or ID.

## Setup

### Prerequisites

- Git
- Node.js for `npm test`
- PowerShell 7 or Windows PowerShell
- GitHub Copilot in VS Code for the agent workflow
- A Python environment only for local MCP server execution and MCP/Python validation

The Todo app can be opened directly from [`src/index.html`](src/index.html). MCP setup is optional unless using Jira, Confluence, GitHub, or Playwright integration.

### MCP environment template

[`docs/SETUP.md`](docs/SETUP.md) is the detailed setup guide. [`mcp/README.md`](mcp/README.md) documents MCP tools and approval constraints.

When local MCP integrations are needed, use [`.env.example`](.env.example) only as a template and create a local `.env` file. Load values into the current shell/session rather than placing credentials in documentation or scripts.

PowerShell example:

```powershell
$env:JIRA_BASE_URL = Read-Host 'Enter Jira base URL'
$env:JIRA_PROJECT_KEY = Read-Host 'Enter Jira project key'
$env:JIRA_PAT = Read-Host 'Enter Jira PAT'
$env:CONFLUENCE_BASE_URL = Read-Host 'Enter Confluence base URL'
$env:CONFLUENCE_PAT = Read-Host 'Enter Confluence PAT'
$env:CONFLUENCE_SPACE_KEY = Read-Host 'Enter Confluence space key'
$env:CONFLUENCE_PARENT_PAGE_ID = Read-Host 'Enter Confluence parent page ID'
```

Optional Jira/Confluence user variables are also supported by the MCP server:

- `JIRA_USER`
- `CONFLUENCE_USER`

Use least-required permissions. Do not commit `.env`, PAT values, private URLs, or other secrets. GitHub MCP authentication is managed by the MCP client and must not be placed in repository configuration or `.env`.

## Validation

Run the available local Todo test:

```powershell
npm test
```

It executes `node --test tests/app.test.js` from [`package.json`](package.json).

Parse the MCP and HITL JSON configuration:

```powershell
Get-Content 'mcp.json' -Raw | ConvertFrom-Json
Get-Content '.github/hooks/agentic-sdlc.json' -Raw | ConvertFrom-Json
```

With a configured virtual environment, compile the MCP Python code:

```powershell
& .\.venv\Scripts\python.exe -m compileall -q mcp
```

Validate the approval chain and inspect workflow status:

```powershell
.\scripts\validate-hitl-chain.ps1
.\scripts\agent-status.ps1
```

The HITL chain validator is a complete-chain check and may report blocked or incomplete work until all approved checkpoint evidence exists.

For MCP retry behavior, a mocked local Python suite is available:

```powershell
python -m unittest discover -s tests -p test_mcp_http_retry.py -v
```

For Playwright browser verification, MCP/Playwright availability is conditional on the local client and external environment. No browser or external integration success is claimed without returned evidence.

## Error Handling

### Todo application

- Blank or whitespace-only task names are rejected; the UI does not add or clear an input for an invalid submission.
- Parsed stored tasks must have a valid string ID and nonblank string name. Malformed JSON and invalid arrays/records load as an empty task list.
- Browser storage access, JSON load, or save failures are caught. If storage is unavailable or a save fails, add/delete operations remain usable in memory where the source still has a document runtime.
- Task text is rendered with `textContent`, avoiding HTML insertion of task names.

### MCP and external integrations

- Jira issue keys must match the repository identifier pattern, and Confluence page IDs must be numeric; invalid IDs stop with a validation error.
- MCP URLs and identifiers are validated before requests. Permanent client/configuration failures are not retried.
- GET requests may retry bounded transient network failures, 429 responses, and 5xx responses. Create POST requests may retry only explicit 429 responses.
- `Retry-After` values above the repository limit stop retrying rather than being waited out early.
- The retry policy uses at most three attempts. Permanent failures and ambiguous create operations stop instead of repeating side-effecting requests.
- Before retrying an uncertain create/delete-style operation, reconcile whether the previous attempt already succeeded. Do not blindly repeat it.

Jira creation requires its approved planning-stage gate, and Confluence creation requires an approved architecture-stage gate unless an explicitly approved stage is supplied. GitHub and draft-PR operations remain controlled by workflow approvals. MCP validation or transport failures must be reported with sanitized endpoint and status information, not guessed credentials or private URLs.

### Workflow and stage runs

Stage-run failures are sanitized and recorded with the stage, attempt, event, error type, and message in [`docs/checkpoints/state.json`](docs/checkpoints/state.json). The repository policy permits at most three attempts:

- Attempt 1: wait 5 seconds before retrying a transient failure.
- Attempt 2: wait 15 seconds before retrying a transient failure.
- Attempt 3: stop if still failing.

Permanent failures such as invalid input, syntax errors, permission denial, or invalid commands are not retried. Missing or rejected approvals block progression. Create, merge, push, and external side-effect operations require reconciliation and explicit policy approval.

## Remaining Concepts and Unresolved Decisions

- **Confluence title-to-page-ID lookup:** unresolved. MCP reads accept a numeric page ID; no repository mechanism currently resolves a page title to an ID.
- **Persistence redesign:** deferred. The current browser app uses localStorage and its key, while any removal or migration of persistence requires separate approval.
- **Editing and completion:** deferred/out of scope.
- **Due dates:** deferred/out of scope.
- **Responsive/advanced redesign:** deferred/out of scope.
- **Formal accessibility or telemetry conformance:** not claimed by current evidence. Observed HTML, live-region, label, and focus styling are present; application telemetry is not evidenced.
- **External operation results:** not claimed. Jira, Confluence, GitHub, and Playwright operations are conditional capabilities until a returned URL or ID is available.
- **Newcomer ticket or issue key:** none is supplied for this README change, so the README uses acceptance IDs and repository evidence rather than inventing a ticket.

## Traceability

Primary evidence for this guide:

| Area | Evidence |
|---|---|
| README requirements | [`docs/requirements.md`](docs/requirements.md) |
| README architecture | [`docs/architecture.md`](docs/architecture.md) |
| Design decisions | [`docs/design-review.md`](docs/design-review.md) |
| README implementation tasks | [`docs/impl-plan.md`](docs/impl-plan.md) |
| Workflow sequence | [`docs/WORKFLOW.md`](docs/WORKFLOW.md) |
| Runtime contract | [`AGENTS.md`](AGENTS.md) |
| Workflow snapshot | [`docs/checkpoints/state.json`](docs/checkpoints/state.json) |
| Checkpoint format | [`docs/checkpoints/README.md`](docs/checkpoints/README.md) |
| Setup | [`docs/SETUP.md`](docs/SETUP.md) |
| MCP behavior | [`mcp/README.md`](mcp/README.md) |
| Verification evidence | [`docs/test-evidence.md`](docs/test-evidence.md) |
| Existing source behavior | [`src/app.js`](src/app.js), [`src/index.html`](src/index.html), [`src/styles.css`](src/styles.css), [`tests/app.test.js`](tests/app.test.js) |

When status or behavior appears to conflict with this README, inspect the linked source or artifact and the newest checkpoint evidence rather than assuming the README or a snapshot is timeless.
