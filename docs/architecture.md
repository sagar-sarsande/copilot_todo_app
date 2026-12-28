# Architecture

## Summary

The Todo application will be a browser-only static web application. It will use semantic HTML for controls, CSS for basic styling, and vanilla JavaScript for task state and browser persistence. This architecture satisfies the approved requirements without introducing a backend or framework dependency.

Traceability: requirements in `docs/requirements.md`, including validated task names, per-task delete behavior, and `localStorage` persistence.

## Mermaid Diagram

```mermaid
flowchart TD
    User[User] --> UI[HTML and CSS Interface]
    UI --> Controller[JavaScript Todo Controller]
    Controller --> State[In-memory Task State]
    Controller --> Storage[Browser localStorage]
    Storage --> Controller
    State --> UI
```

## Components

| Component | Responsibility | Inputs | Outputs |
|---|---|---|---|
| HTML interface | Provides task input, Add Task button, task list, and per-task Delete buttons | User interaction | DOM events |
| CSS stylesheet | Applies basic readable and accessible styling | HTML structure | Styled interface |
| Todo controller | Validates input, trims names, updates task state, renders tasks, and handles delete actions | DOM events and stored data | DOM updates and storage writes |
| localStorage adapter | Reads and writes the task collection safely | Task array or storage key | Valid task array or empty array |
| In-memory task state | Holds the current task collection during the page session | Add/delete operations | Task collection for rendering |

## Technology Choices

- HTML5 for the application structure and semantic controls.
- CSS for basic layout and styling.
- Vanilla JavaScript for application behavior and persistence.
- Browser `localStorage` with a single application-specific JSON key.
- No backend, database, framework, external package, or third-party runtime.

## Data Flow

1. On page load, the localStorage adapter reads the configured key.
2. Invalid, unavailable, or missing stored data produces an empty task array.
3. The controller renders the restored tasks.
4. Add Task validates that the trimmed input is not empty.
5. A valid task is appended to in-memory state and persisted by the localStorage adapter.
6. The interface rerenders the task list.
7. Delete removes only the selected task identity from state, persists the updated array, and rerenders.

## Security

Task names are rendered as text nodes or equivalent DOM text APIs rather than interpreted HTML. No authentication or server-side secret handling is required. Browser data is user-local and may be inspected or cleared by the browser owner.

## Reliability and Error Handling

- Missing, malformed, or inaccessible `localStorage` data shall fall back to an empty task list.
- Storage write failures shall not prevent the in-memory list from updating; if durable storage fails, the UI shall remain usable for the current session.
- Empty or whitespace-only input shall produce no task and no storage write.
- Rendering and delete operations shall act on the task data without rendering stored strings as HTML.

## Scalability and Observability

The architecture targets a small browser-local task collection. No metrics, telemetry, or server-side observability is required. Runtime behavior should remain responsive for ordinary localStorage usage; no capacity target is specified by the approved requirements.

## Tradeoffs

- Vanilla JavaScript minimizes setup and dependencies but does not provide framework-level state or test tooling.
- `localStorage` provides reload persistence but is not synchronized across devices or tabs as a requirement.
- A static implementation is appropriate for the current scope and out-of-scope backend requirements.

## Open Architecture Decisions

- The exact task identifier format and localStorage JSON shape are resolved in `docs/design-review.md`: use `copilotTodo.tasks.v1`, JSON objects with `id` and `name`, and a safe empty-state fallback.
- The repository should use a conventional static layout such as `index.html`, `styles.css`, and `app.js`, subject to implementation planning approval.
