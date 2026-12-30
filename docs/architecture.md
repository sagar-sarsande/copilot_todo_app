# Architecture

## Summary

This document defines the documentation architecture for the approved root README change. It is an architecture proposal, not a description of work already implemented for the README. The target README is a comprehensive, repository-grounded newcomer guide covering both the static Todo application and the Agentic SDLC repository. It must distinguish verified implementation evidence from approved targets, proposed work, deferred features, pending checkpoints, and unresolved decisions.

The architecture applies only to README documentation. It does not authorize README editing, source changes, test changes, external writes, checkpoint updates, commits, or later workflow stages. Human architecture approval is required before this proposal proceeds.

This proposal uses repository evidence only. It adds no ticket key, external operation result, credential, private URL, or assumed integration outcome.

## Purpose and Audiences

### Purpose

The README shall:

- introduce the repository's two related parts: a minimal static Todo browser app and an Agentic SDLC workflow;
- orient a newcomer to setup, repository structure, current behavior, workflow, validation, and status;
- explain implemented behavior separately from approved targets or deferred/proposed work;
- provide actionable commands and links that exist in the repository;
- expose unresolved decisions and remaining work without presenting them as implemented.

### Audiences

| Audience | README need | Evidence emphasis |
|---|---|---|
| New contributor | How to set up locally, understand the app, run tests, and locate source/docs | `package.json`, `src/`, `tests/`, `docs/SETUP.md`, scripts |
| Workflow participant | How stages, agents, approvals, checkpoints, and draft PR governance work | `AGENTS.md`, `docs/WORKFLOW.md`, `.github/`, `docs/checkpoints/` |
| Reviewer | How to verify claims, identify status, and distinguish current source from proposals | Traceability links, status labels, validation commands |
| Integration operator | What MCP servers and environment variables are used, and what writes require approval | `mcp.json`, `mcp/README.md`, `.env.example`, integration policy |

## Architecture Diagram

```mermaid
flowchart TD
    Repo[Repository evidence] --> Source[Approved requirements and source files]
    Repo --> App[Todo implementation and tests]
    Repo --> Workflow[Workflow agents, scripts, state, checkpoints]
    Repo --> MCP[MCP configuration and integration docs]

    Source --> Extract[README evidence classifier]
    App --> Extract
    Workflow --> Extract
    MCP --> Extract

    Extract --> Status{Status model}
    Status --> Implemented[Implemented]
    Status --> Proposed[Approved proposal or target]
    Status --> Deferred[Deferred or out of scope]
    Status --> Pending[Pending or blocked state]
    Status --> Unresolved[Unresolved decision]

    Extract --> Sections[README section architecture]
    Sections --> Intro[Project orientation]
    Sections --> AppSec[Application structure and behavior]
    Sections --> WorkflowSec[Eight-stage workflow and approvals]
    Sections --> SetupSec[Setup and validation]
    Sections --> EvidenceSec[Repository map and traceability]
    Sections --> ErrorSec[Application, MCP, and workflow errors]

    Intro --> README[Root README.md]
    AppSec --> README
    WorkflowSec --> README
    SetupSec --> README
    EvidenceSec --> README
    ErrorSec --> README

    README --> Review{Human documentation review}
    Review -->|Requested changes| README
    Review -->|Architecture approval| FutureStage[Later README implementation stage]
    FutureStage --> SeparateCommit[Separate implementation and commit gates]

    classDef open fill:#fff3cd,stroke:#856404;
    class FutureStage,SeparateCommit open;
```

## Component Responsibilities

| Component | Responsibility | Evidence and boundaries |
|---|---|---|
| README introduction | Identify the static Todo app and the Agentic SDLC repository accurately; summarize audiences and navigation | [README.md](../README.md), [requirements](requirements.md) |
| Application status section | Explain implemented Todo behavior and browser structure without overstating runtime features | [src/index.html](../src/index.html), [src/app.js](../src/app.js), [src/styles.css](../src/styles.css), [tests/app.test.js](../tests/app.test.js) |
| Workflow section | Explain the eight stages, stage artifacts, agent roles, approval gates, commit separation, and draft-only PR rule | [AGENTS.md](../AGENTS.md), [docs/WORKFLOW.md](WORKFLOW.md), [scripts/](../scripts/) |
| Repository map | Map root files and folders to their responsibilities and provide working relative links | Repository root and the linked evidence files |
| Status section | Separate implemented, proposed, deferred, pending, and unresolved items using live checkpoint guidance | [docs/checkpoints/state.json](checkpoints/state.json), [docs/checkpoints/README.md](checkpoints/README.md), [scripts/agent-status.ps1](../scripts/agent-status.ps1) |
| Setup and validation section | Document prerequisites, local environment setup, secret handling, tests, MCP/configuration checks, and HITL validation | [package.json](../package.json), [.env.example](../.env.example), [mcp.json](../mcp.json), [docs/SETUP.md](SETUP.md) |
| Error-handling section | Document Todo input/storage errors, MCP request/retry errors, and workflow stage-run/approval failures | [src/app.js](../src/app.js), [tests/app.test.js](../tests/app.test.js), [AGENTS.md](../AGENTS.md), [mcp/README.md](../mcp/README.md) |
| Traceability section | Connect README claims to repository evidence and requirement IDs/acceptance criteria where applicable | [docs/requirements.md](requirements.md), source files, tests, and checkpoint evidence |

## Technology Choices and Rationale

- **Root Markdown with relative repository links:** Markdown is the repository's existing documentation format and keeps evidence navigable without introducing a documentation toolchain.
- **Mermaid for workflow/application relationships:** The repository already uses Mermaid in `README.md`, `docs/WORKFLOW.md`, and architecture artifacts. Mermaid is sufficient for visual structure and does not require a rendering dependency.
- **Tables and concise headings:** Tables support side-by-side status and repository maps; headings and lists keep the newcomer guide scannable.
- **Repository evidence as the source of truth:** Claims should cite or link existing files. No new runtime documentation framework or external content service is required.
- **Vanilla application description:** The README must describe `src/index.html`, `src/styles.css`, and `src/app.js` as semantic HTML, CSS, and vanilla JavaScript. It must not imply React, a frontend framework, or a backend Todo service exists.
- **Local FastMCP description:** The README must describe `mcp/server.py` as a Python FastMCP integration server and distinguish it from the browser Todo runtime.
- **Status snapshots, not timeless claims:** `docs/checkpoints/state.json` is an inspectable snapshot. The README should direct readers to `scripts/agent-status.ps1` and checkpoint files for current status.

## Content-Flow and Section Structure

The README should follow this information flow:

1. **Title and purpose:** state that this repository contains a static Todo app and an Agentic SDLC workflow.
2. **Implemented application summary:** add, trim, reject blank, delete, restore/save localStorage, and persist-failure fallback as implemented behavior.
3. **Repository architecture:** briefly explain static HTML/CSS/vanilla JavaScript and the separate local Python MCP integration server.
4. **Repository status model:** explain implemented, proposed/target, deferred/out of scope, pending/blocked, and unresolved labels.
5. **Repository map:** list `src/`, `tests/`, `mcp/`, `scripts/`, `docs/`, `docs/checkpoints/`, `docs/templates/`, `.github/`, `mcp.json`, `package.json`, and `AGENTS.md`.
6. **Application behavior and structure:** link HTML, JavaScript, CSS, and tests; document observed accessibility features without claiming formal conformance.
7. **Eight-stage workflow:** present Requirements, Architecture, Design Review, Implementation Planning, Implementation, Review, Verify, and PR in order.
8. **Setup:** prerequisites, `.env.example` copy, environment loading, MCP setup, and secret handling.
9. **Validation:** `npm test`, JSON parsing/configuration checks, HITL validation/status commands, and applicable MCP or browser validation.
10. **Error handling:** separate browser/Todo, MCP/integration, and stage-run/approval behavior.
11. **Unresolved decisions and remaining work:** Confluence title lookup and mismatch between the prior architecture proposal and current implementation.
12. **Traceability and status links:** requirements, architecture, workflow, checkpoint state, and status tooling.

A current implementation mismatch must not be hidden in a status table. It should be stated explicitly: source currently loads/saves `copilotTodo.tasks.v1` and has custom/responsive CSS, while the earlier architecture proposal targets ephemeral state and default presentation. The proposal is not evidence of implemented runtime behavior.

## Repository-to-README Evidence Flow

1. Read the approved requirements and classify each README statement as implemented, proposed/target, deferred/out of scope, pending/blocked, or unresolved.
2. Inspect source and tests for implementation claims.
   - `src/app.js` is evidence for trimming, blank rejection, text rendering, deletion, storage load/save, and storage-failure fallback.
   - `src/index.html` is evidence for semantic form/label/list structure and live-region markup.
   - `src/styles.css` is evidence for custom styling and responsive rules.
   - `tests/app.test.js` is evidence for normalization, persistence, storage failure, DOM add/delete, and reload behavior.
3. Inspect workflow artifacts for process claims.
   - `AGENTS.md` defines stage ownership and transient/permanent retry boundaries.
   - `docs/WORKFLOW.md` and scripts define stage sequence and HITL gates.
   - `docs/checkpoints/state.json` and `docs/checkpoints/README.md` provide a status snapshot and decision-record format.
4. Inspect setup/MCP artifacts for commands and configuration claims.
   - `package.json` defines `npm test`.
   - `.env.example` supplies the local variable template.
   - `mcp.json` registers GitHub, Playwright, and `agentic-sdlc` servers.
   - `mcp/README.md` identifies server tools and approval constraints.
5. Write only claims supported by these artifacts. Mark external operations conditional because no external call or result is established by this README architecture.
6. Review for conflicting truth: never call a proposal implemented, never invent a ticket or URL, and never imply that a service request succeeded without a returned result.

## Implemented vs Proposed Status Model

| Label | Meaning in README | Example |
|---|---|---|
| **Implemented** | Verified by current source and/or tests | Add/delete, trimming, localStorage load/save, DOM text rendering, storage fallback |
| **Approved proposal / target** | Present in approved requirements or architecture but not proved by current source | Earlier target of ephemeral state and default presentation; target behavior remains separate from current runtime |
| **Deferred / out of scope** | Explicitly excluded for the current cycle | Due dates, editing, completion, backend persistence, advanced/responsive redesign |
| **Pending / blocked** | Recorded checkpoint or unresolved operational state | Architecture approval pending; Confluence title resolution unresolved |
| **Unresolved** | A repository gap with no decided implementation | Exact title-to-page-ID lookup mechanism |

The README should use these labels directly or in a table/legend. The checked-in `docs/checkpoints/state.json` is an evidence snapshot; it should not be described as current at all times. At the time of this architecture artifact, the snapshot recorded requirements as approved and architecture as pending.

## Application and Workflow/Framework Structure

### Todo application structure

- `src/index.html`: static browser document, semantic form/label, text input, submit button, task list, live region, and script/style links.
- `src/styles.css`: custom styling and responsive CSS for the existing browser UI.
- `src/app.js`: DOM event handling, task normalization and ID creation, localStorage adapter, task mutation, and DOM rendering. It is vanilla JavaScript, not a framework application.
- `tests/app.test.js`: Node test coverage for validation, persistence parsing, storage failures, and DOM behavior.
- `package.json`: private Node package with a single `npm test` script.

### Repository workflow/framework structure

- `.github/agents/` and the root orchestrator contract: stage ownership and ordered handoff.
- `.github/prompts/`, `instructions/`, `hooks/`, and `skills/`: reusable Copilot workflow behavior and policy.
- `mcp/` and `mcp/server.py`: local Python FastMCP tools for Jira read/create, Confluence read/create, and workflow state.
- `scripts/`: state/run/approval recording and HITL-chain validation.
- `docs/checkpoints/`: detailed approvals plus machine-readable `state.json`.
- `docs/templates/`: stage document templates.

## Data Flow

### README claim flow

```text
Repository evidence
  -> source and artifact inspection
  -> status classification
  -> README section draft
  -> internal repository-link/command review
  -> human architecture approval
  -> later implementation planning and README update
```

No README claim is promoted to implemented status solely because it appears in an earlier proposal. Source or tests must establish the implementation fact.

### Newcomer setup and validation flow

1. Read the README project and repository status sections.
2. Inspect `package.json` and run `npm test` after the Node test runner environment is available.
3. Copy `.env.example` to local `.env` only if MCP integration setup is needed.
4. Load or enter required values in the local shell/environment; do not commit credentials.
5. Inspect `mcp.json` and relevant JSON hooks as configuration evidence.
6. Run applicable MCP/configuration and HITL checks.
7. Use `scripts/agent-status.ps1` and `docs/checkpoints/state.json` to inspect workflow status.

The README must not present MCP or Playwright as having been run unless returned evidence exists. The checked-in setup instructions support local configuration checks, not successful external operations.

## Interfaces and Contracts

### README claim contract

Each durable README statement should have:

- an evidence source or existing repository link;
- a status label, when implementation status is relevant;
- a command or path that exists, or a clearly marked conditional section;
- no credential, private URL, ticket key, or external result that is not repository-evidenced.

### Section contract

- Newcomer sections must be actionable and not merely descriptive.
- File/folder links must be relative and point to existing paths.
- Commands must match existing scripts or package configuration.
- External integration capabilities must be qualified as configuration/tool capabilities, not successful operations.
- Proposed and implemented states must appear together only with an explicit label that prevents confusion.

### Workflow contract

The README should state:

- each stage stops at a human approval gate;
- stage artifacts and checkpoint approvals are separate concepts;
- approval of the architecture stage does not equal commit consent;
- commit or PR creation requires the separately documented approvals;
- PR creation is draft-only until the documented human process marks it ready;
- approval and commit confirmation are separate decisions.

### Validation contract

The README may reproduce only these repository-supported commands:

```powershell
npm test
Get-Content mcp.json -Raw | ConvertFrom-Json
Get-Content .github/hooks/agentic-sdlc.json -Raw | ConvertFrom-Json
& .\.venv\Scripts\python.exe -m compileall -q mcp
.\scripts\validate-hitl-chain.ps1
.\scripts\agent-status.ps1
```

`validate-hitl-chain.ps1` is a chain check and is not evidence that the chain is complete while approval files remain missing or non-approved. `npm test` is the only package test command declared in `package.json`.

## Error-Handling Subsections

### Todo input and browser storage

- Empty or whitespace-only input: implemented JavaScript returns no task and no mutation.
- Valid input: task names are trimmed; a generated ID and trimmed name are added, the input is cleared, and the list is rerendered.
- Task deletion: remove only the matching selected task ID and rerender.
- Storage load/save: malformed JSON or invalid stored entries are ignored/fallback to an empty list; exceptions and missing storage return safe local behavior.
- Persistence failure: the code keeps in-memory operations usable and returns a save failure; it does not claim external or durable success.
- DOM rendering: user task names use text-content APIs rather than HTML interpretation.

The README must not state that browser storage redesign is complete. It is a mismatch area where earlier proposed architecture conflicts with current source behavior.

### MCP request handling

- Inputs and URLs/IDs must be validated according to MCP tool contracts; invalid input is a permanent failure and is not retried.
- Jira create and Confluence create operations require their approval constraints.
- Confluence reads accept a page ID; title-to-page-ID resolution is unresolved and must not be guessed.
- GitHub authentication is managed by the GitHub MCP client, while local Jira/Confluence credentials belong in local environment variables.
- Transient infrastructure failures may be retried only when the repository policy marks them transient and the attempt limit permits it.
- Permanent failures, permission denials, invalid commands, and ambiguous side effects stop or block progression.

### Stage-run and approval handling

- Start and end events should be recorded through the stage-run mechanism for the active workflow.
- Failure text must be sanitized and include stage/step and attempt context without credentials or unrelated sensitive content.
- Maximum attempts are three, with only transient failures eligible for retry and with the repository-defined waits.
- Resume the failed step; do not blindly restart a workflow or repeat an uncertain create/delete operation.
- Missing, rejected, or changes-requested approval blocks later stages. The README must not imply progression occurred.
- PR creation remains draft-only and requires the documented approval process.

## Security, Resilience, Scaling, and Observability

### Security

- Never include PATs, tokens, private URLs, credentials, or secret values in README text or examples.
- Describe copying `.env.example` to local `.env` and keep secrets out of commits and documentation.
- GitHub authentication is external to the local `.env` setup.
- Jira and Confluence read/create operations require least-privilege credentials and explicit approval for writes.
- Render task names as text, not markup.

### Resilience

- Todo operations remain usable when storage is unavailable or malformed.
- Workflow retries are bounded and transient-only; permanent and ambiguous operations stop.
- The README should describe blocked and approval outcomes instead of assuming success.

### Scaling

No runtime scaling requirement is evidenced for the Todo app or documentation. The README is a static file and should remain concise and navigable; no documentation platform or server is proposed.

### Observability

- Workflow observability exists through `docs/checkpoints/state.json`, stage-run records, approval Markdown, `scripts/agent-status.ps1`, and stage-run scripts.
- Sanitized stage-run failures and retry metadata are the relevant workflow telemetry.
- No Todo application telemetry requirement or runtime analytics implementation is evidenced.
- HTML live-region markup is an accessibility behavior, not application telemetry.

## Accessibility and Observability Documentation Contract

The README should report only:

- semantic `main`, `h1`, `form`, `label`, text input, submit button, and `ul` structure;
- `aria-live="polite"` on the task list;
- `aria-label` text on Delete controls;
- `:focus-visible` keyboard-focus styling;
- no claim of formal WCAG conformance or a completed accessibility audit.

Workflow observability should be described with links to state, approval, status, and run-record evidence. The README must not claim telemetry for the Todo application.

## Setup and Validation Architecture

### Setup inputs

- Required tools: Git, GitHub CLI `gh`, PowerShell, GitHub Copilot/VS Code, and the least-required Jira/Confluence credentials for applicable integrations.
- Node test runtime: the repository package declares `npm test`.
- Python/MCP environment: the repository setup examples use `.venv` and `mcp/requirements.txt` for the local server environment.
- MCP configuration: root `mcp.json` and `.env.example`.

### Validation evidence

- `npm test` for the Node test suite declared in `package.json`.
- JSON parsing checks for `mcp.json` and the HITL hook configuration.
- Python compile check for `mcp` when a local virtual environment is available.
- `validate-hitl-chain.ps1` for full eight-stage approval-chain completeness.
- `agent-status.ps1` for current stage and approval-record summary.
- Browser/UI validation is Playwright MCP's configured role; no run is claimed without returned evidence.

## Unresolved Decisions

1. **Confluence title-to-page-ID lookup:** the current MCP `confluence_get_page` path accepts a page ID. A title search/resolution mechanism or explicit human disambiguation step remains unresolved. README text must state this gap rather than suggest a guessed mapping.
2. **Architecture proposal vs current app behavior:** earlier architecture proposed ephemeral in-memory tasks and default browser presentation, but current source implements localStorage persistence and custom CSS. README text must label target architecture separately and accurately state current behavior.
3. **Persistence redesign:** removing or migrating `copilotTodo.tasks.v1`, changing browser behavior, or implementing a backend is deferred and not part of this README task.
4. **Human architecture approval:** this architecture proposal requires a separate human decision. The proposed approval location is `docs/checkpoints/architecture-approval.md`; no approval file or workflow state is to be created or changed during this stage.

## Tradeoffs

- **Comprehensive vs concise:** the README should remain scannable with headings and tables while still covering setup, status, structure, validation, and error handling.
- **Repository evidence vs convenience:** the README will repeat fewer inferred claims and use explicit status labels instead of synthesizing external behavior.
- **Current implementation vs approved target:** the README may document both, but it must keep source truth and proposal truth separate.
- **Single README vs separate status docs:** the README is a newcomer index and should link to detailed status/checkpoint docs rather than duplicate mutable state snapshots.
- **Static Markdown vs generated docs:** a maintained Markdown file is smaller, immediately inspectable, and consistent with the repository; no build-time documentation system is required.
- **Detail vs secret safety:** setup examples use variable names and shell prompts rather than operational credentials or private URLs.

## Rejected Alternatives

- **Treat the existing architecture proposal as runtime truth:** rejected; source evidence proves localStorage and custom CSS are present.
- **Use external documentation claims or assume MCP/API success:** rejected; repository evidence and returned operation evidence are required.
- **Invent a ticket key or operation outcome:** rejected; no ticket key is supplied for this README change, and no external operation is established.
- **Create or update approval/checkpoint state as part of architecture:** rejected; human approval and later stage progression require the workflow gates.
- **Use chat input as requirements-source fallback:** rejected; source intake and missing-input behavior remain stop/block conditions.
- **Claim formal accessibility or telemetry conformance:** rejected; only observed HTML, CSS, live-region, focus, and workflow observability are evidenced.
- **Use Playwright or external integrations as setup completion evidence:** rejected; browser/integration checks are conditional and no result is assumed.
- **Put all mutable state directly in the README:** rejected; status snapshots belong in checkpoint files and scripts; the README should link to the live sources.

## Tradeoffs and Rejected Alternatives

This section combines the stage-level tradeoffs and rejected alternatives required by the architecture template.

## Traceability

| README requirement | Architecture response | Evidence |
|---|---|---|
| README-01: project/application and Agentic SDLC introduction | Purpose, audiences, application and workflow structures, and evidence flow | [docs/requirements.md](requirements.md), [src/](../src/) |
| README-02: repository map | Repository map and component responsibilities | Root files/folders listed in requirements; [AGENTS.md](../AGENTS.md) |
| README-03: implemented/proposed/deferred status | Status model and implemented/current mismatch section | [src/app.js](../src/app.js), [docs/architecture.md](architecture.md), [docs/checkpoints/state.json](checkpoints/state.json) |
| README-04: eight-stage workflow and gates | Workflow section, stage contract, and draft-PR constraint | [docs/WORKFLOW.md](WORKFLOW.md), [AGENTS.md](../AGENTS.md), [docs/checkpoints/README.md](checkpoints/README.md) |
| README-05: application and workflow/MCP errors | Todo, MCP, stage-run, retry, and approval error subsections | [tests/app.test.js](../tests/app.test.js), [AGENTS.md](../AGENTS.md), [mcp/README.md](../mcp/README.md) |
| README-06: setup and validation | Setup/validation flow and exact repository-supported commands | [package.json](../package.json), [.env.example](../.env.example), [docs/SETUP.md](SETUP.md), [mcp.json](../mcp.json) |
| README-07: accessibility and observability | Explicit evidence limits and workflow observability sources | [src/index.html](../src/index.html), [src/styles.css](../src/styles.css), [docs/checkpoints/state.json](checkpoints/state.json) |
| README-08: unresolved decisions and mismatch | Unresolved decisions and mismatch documentation | [docs/requirements.md](requirements.md), [src/app.js](../src/app.js), [docs/architecture.md](architecture.md) |
| README-09: documentation-only, newcomer-readable | Scope and boundaries; no repository behavior changes | This architecture artifact and the approval requirement |
| README-10: existing links/commands and `.env.example` | Interface and validation contracts; repository-relative links | [.env.example](../.env.example), [package.json](../package.json), existing scripts |

## Scope and Boundaries

This architecture stage changes `docs/architecture.md` only. It does not edit `README.md`, source, tests, scripts, MCP/configuration files, checkpoint state, approval records, or later-stage artifacts. It does not create `docs/checkpoints/architecture-approval.md` or record approval. It makes no external Jira, Confluence, GitHub, or Playwright operation and creates no commit.

The architecture proposal requires explicit human approval in the separate checkpoint process. After that approval is granted, README implementation remains a later stage with its own design/implementation planning and approval controls as applicable.