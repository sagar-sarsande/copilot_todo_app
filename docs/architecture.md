# Architecture

## Summary

This architecture covers the browser-only Todo application and the repository's requirements and approval workflows. The Todo implementation remains a static HTML/CSS/vanilla-JavaScript application with browser `localStorage` and has no backend or network integration. Separately, the repository workflow may retrieve requirements through read-only Jira/Confluence MCP source retrieval; this architecture stage performs no external fetch or write.

Traceability: approved requirements in `docs/requirements.md` for Jira key `EPMCDMETST-84151` (Jira issue ID `14772797`, returned issue ID). The source Jira content was returned as `14772797` and requires no Jira or Confluence write or fetch for this architecture stage.

## Mermaid Diagram

```mermaid
flowchart TD
    User[Human User] --> TodoUI[Todo HTML and CSS UI]
    TodoUI --> TodoController[Todo JavaScript Controller]
    TodoController --> TodoState[In-memory Task State]
    TodoController --> StorageAdapter[localStorage Adapter]
    StorageAdapter --> BrowserStorage[(Browser localStorage<br/>copilotTodo.tasks.v1)]

    SourceFile[input/user-story.md] --> Intake[Requirements Source Intake]
    Intake -->|jira| JiraReader[Jira MCP issue reader]
    Intake -->|confluence| ConfluenceResolver[Title-to-ID Resolver - open decision]
    ConfluenceResolver --> ConfluenceReader[Confluence MCP page-ID reader]
    Intake -->|text| TextStory[Plain-text source]
    JiraReader --> RelatedRequirements[Related Requirement Review]
    ConfluenceReader --> RelatedRequirements
    TextStory --> RelatedRequirements
    RelatedRequirements --> Clarifier[Ask 2-3 story-specific questions]
    Clarifier --> RequirementsDoc[docs/requirements.md]
    RequirementsDoc --> ArchitectureDoc[docs/architecture.md]

    ArchitectureDoc --> HILT[Human Stage Approval]
    HILT -->|approved| CommitPrompt[Separate Commit Confirmation]
    HILT -->|not approved| Pause[Pause workflow]
    CommitPrompt -->|confirmed| StageScope[Stage-scoped file and hunk plan]
    CommitPrompt -->|declined| Pause
    StageScope --> SecretCheck[Exclude secrets and unrelated hunks]
    SecretCheck --> OneCommit[One commit for approved stage]

    classDef open fill:#fff3cd,stroke:#856404;
    class ConfluenceResolver open;
```

## Components

| Component | Responsibility | Inputs | Outputs |
|---|---|---|---|
| Todo UI | Collect task name and optional due date; edit or clear due dates; display date-only values | User submit/edit/clear events | DOM events and rendered task list |
| Todo controller | Validate task names and due-date format, maintain in-memory state, and coordinate create/edit/clear operations | UI events and stored tasks | Updated task state and render requests |
| In-memory task state | Hold the active task collection for the current page session | Create/edit/clear/delete operations | Task objects for rendering and persistence |
| localStorage adapter | Load, normalize, and persist task JSON safely | Browser storage reads/writes | Task array or safe empty fallback |
| Requirements source intake | Read exactly one selected source type from `input/user-story.md` and stop on missing/empty input | Jira key, Confluence title, or plain text | One read-only source object; no chat fallback |
| Jira reader | Read a Jira issue by key through the existing MCP read-only tool | Jira issue key | Returned issue content and returned issue ID for traceability |
| Confluence title resolver | Resolve an exact Confluence title to a page ID when title-based intake is selected | Confluence page title | Candidate page ID or explicit ambiguity/no-match result |
| Confluence reader | Read a page through the existing MCP page-ID-only reader | Resolved page ID | Read-only page content |
| Requirements merge controller | Ask 2-3 story-specific questions, revise only source-related requirements, and surface conflicts | Retrieved source and existing requirements | Updated requirements plus unresolved conflict prompts |
| Architecture approval checkpoint | Record human stage approval without implying commit consent | Human approval decision | Approved/rejected/changes-requested state in checkpoint file |
| Commit confirmation controller | Request separate explicit confirmation after stage approval and build a stage-only commit scope | Approved stage and changed files/hunks | One eligible commit or a paused workflow |

## Technology Choices

- **HTML5/CSS**: semantic, accessible controls and basic styling match the static application requirement; no framework dependency is needed.
- **Vanilla JavaScript**: preserves the current architecture and provides straightforward task-state, due-date, and persistence logic.
- **Browser `localStorage`**: reload persistence is local and requires no backend or account service. The existing key `copilotTodo.tasks.v1` remains the compatibility boundary.
- **JSON task objects**: keep `id` and `name`, add optional `dueDate` only when selected, and omit it or use `null` for no date.
- **MCP read-only tools**: use `jira_get_issue` for Jira keys and `confluence_get_page` for page IDs. No MCP create/write tool is used.
- **Mermaid**: documents component and data-flow boundaries in repository-native Markdown.

### Date representation

A due date is a date-only string matching `^\d{4}-\d{2}-\d{2}$.` The UI stores and renders the text directly; it does not construct `Date` objects, apply timezone conversion, or use locale formatting. Invalid values are rejected by validation rather than normalized. This is satisfied for examples such as `2026-01-15`.

## Data Flow

### Todo create/edit/clear flow

1. On load, the localStorage adapter reads `copilotTodo.tasks.v1`.
2. It accepts legacy objects with `id` and `name` and normalizes them to in-memory tasks with no `dueDate` property. It rejects malformed entries, duplicate IDs, and whitespace-only names while retaining valid legacy entries.
3. Create: the controller trims the task name, validates an optional date, adds the task with `dueDate` only when present, persists the task array, and rerenders.
4. Edit: the selected task receives a valid date through the edit UI, persisted with its existing ID and name.
5. Clear: the controller removes `dueDate` from the selected task, persists the task array, and rerenders without a due-date label.
6. A storage write failure leaves the in-memory state and current UI usable, but persistence is not claimed successful.

### Requirements input flow

1. Read `input/user-story.md`; missing or empty input stops the requirements stage and requests user input.
2. Parse exactly one of `jira`, `confluence`, or `text`. Multiple or unknown source types are invalid; chat is not a fallback source.
3. For `jira`, read only with the Jira key through the MCP read tool. Jira key `EPMCDMETST-84151` maps to the returned issue ID `14772797` and is the traceability pair for this story.
4. For `confluence`, resolve the exact title to a page ID using an approved resolver approach, then read with `confluence_get_page`.
5. For `text`, use the complete source text directly. No external retrieval occurs.
6. Ask 2-3 focused, story-specific clarifying questions before updating requirements.
7. Revise only requirements related to the selected source. Preserve unrelated requirements. If a conflict is found, present it to the human and do not silently overwrite the existing requirement.

### Approval and commit flow

1. Architecture work proposes `docs/checkpoints/architecture-approval.md` for human review.
2. Approval is separate from commit consent. An approved architecture stage never creates a commit automatically.
3. After stage approval, the orchestrator asks for explicit commit confirmation.
4. If confirmed, prepare a stage-scoped file/hunk plan covering only the approved stage artifact, its approval/checkpoint evidence, central state/run record, and stage-owned code or tests.
5. Exclude secrets and unrelated files or hunks. Create exactly one commit for the stage. If declined, pause and do not proceed until the decision is resolved.

## Interfaces and Contracts

### Task data contract

```text
Task {
  id: string,
  name: string,
  dueDate?: string  // YYYY-MM-DD; absent when no due date
}
```

- `id` and `name` are required, as in the existing model.
- `dueDate` is optional; `null` from external stored content is not required and should be normalized as absent.
- Legacy `{id, name}` records remain valid and load without a due date.
- Persistence uses the existing key `copilotTodo.tasks.v1` and JSON-array storage; do not migrate in-place by discarding unknown fields.

### Requirements source contract

```text
source_type: jira | confluence | text
source_value: <key | exact page title | complete text>
```

Exactly one supported source type is required. Missing or empty files block progression.

### Read-only external contract

- Jira: `jira_get_issue(issue_key)`; read access only.
- Confluence: `confluence_get_page(page_id)`; read access only.
- There is no architecture-time Jira or Confluence read/write operation; external access is a contract for the requirements stage and must remain read-only.

### UI contract

- Creation exposes task name plus optional due-date input.
- A task created with a due date renders that exact date string.
- A task created without a due date renders no due-date label.
- Editing exposes change and clear actions; clearing removes the optional date.

## Security, Resilience, Scaling, and Observability

### Security

- Render task names and due dates through text APIs, not HTML interpretation.
- Do not log credentials or stored task content.
- Keep MCP tokens in environment variables and never commit secrets.
- Commit planning verifies staged file lists and hunk ownership; unrelated files and secret-bearing changes are excluded.
- No authentication or backend authorization layer is introduced because the approved scope is browser-local.

### Resilience and Error Handling

- Missing, malformed, or inaccessible `localStorage` data falls back to an empty list or valid legacy subset, never a page crash.
- Legacy tasks remain valid when `dueDate` is absent.
- Invalid due-date strings are rejected and produce no persistence mutation.
- Storage write failures update only the session state and must be reported in UI behavior or logs when available.
- MCP retrieval failures classify permanent versus transient; invalid or missing source input is permanent and not retried.
- Stage or commit operations stop and preserve existing state on permanent failure; transient infrastructure retries follow repository transient-error limits.

### Scaling

The target is an ordinary small browser-local task collection. Local rendering and JSON serialization scale only within one browser profile; no server, sharding, or multi-device synchronization is assumed.

### Observability

There is no server telemetry for this static app. For workflow stages, central run state remains the audit record, with stage/step, attempt count, and sanitized failure information. Architecture and requirement decisions remain traceable in Markdown checkpoint artifacts. Browser runtime metrics are unnecessary unless a later approved requirement introduces them.

## Tradeoffs

- A browser-only architecture avoids infrastructure cost and credential exposure but cannot synchronize tasks across devices or tabs as an explicit requirement.
- Omitting a due-date property is more backward-compatible than persisting `null` or migrating every legacy record on load.
- Keeping date strings separate from `Date` objects avoids timezone and locale drift, at the cost of client-side date arithmetic; no date arithmetic is required.
- Title resolution is deferred where possible to an explicit open design decision because the current MCP can read only by page ID.
- A stage approval checkpoint is intentionally not commit consent because the repository requires two separate human decisions.

## Rejected Alternatives

- **Framework or backend for this todo feature**: rejected because the approved requirements require only static browser behavior and persistence.
- **Automatic UTC/ISO datetime conversion**: rejected because due dates are explicitly date-only and timezone-free.
- **Replacing legacy task objects during load**: rejected because it could invalidate existing tasks and lose backward compatibility.
- **Chat fallback for requirements intake**: rejected by the approved requirement; missing or empty file input must stop and request user input.
- **Automatic commit after stage approval**: rejected because approval and commit confirmation are separate required decisions.
- **Including unrelated files or secret-bearing hunks**: rejected by the stage-scoped commit policy.

## Open Architecture Decisions

1. **Confluence title-to-page-ID resolution** is unresolved. Options to evaluate in design review include:
   - an exact-title search endpoint or CQL/search capability outside the current MCP, only if available and explicitly added;
   - a repository-maintained title-to-ID mapping;
   - human disambiguation when duplicate titles or no match is found.

   The current MCP exposes `confluence_get_page(page_id)` only, with no title lookup tool. Therefore, a title source must not be silently converted or guessed. Duplicate titles require a page-ID choice or an explicit ambiguity outcome.
2. **Task edit UI shape** (inline controls or a modal) is left to design review and implementation; both are valid if they provide change and clear actions and preserve date-only text.
3. **Storage write feedback** should be resolved in design review, while preserving the requirement that session state remain usable on write failure.
4. **Commit/hunk tooling** is an implementation detail; eligible scope must be explicitly validated before staging.

## Scope and Boundaries

Stage 2 changes architecture documentation only. It performs no Jira or Confluence fetch or write, no application code or test edit, no workflow state edit, no approval-file edit, and no commit.
