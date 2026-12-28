# Design Review

## Review Outcome
- Status: changes requested

## Findings

| Severity | Area | Finding | Recommendation | Decision |
|---|---|---|---|---|
| Medium | Persistence | `localStorage` availability and malformed JSON are not covered by a concrete storage-key or migration format. | Define a versioned JSON payload or a string array with strict validation and a safe fallback to an empty list. | Accepted for implementation planning |
| Medium | Task identity | Delete behavior depends on distinguishing tasks, but duplicate names are allowed because no uniqueness requirement exists. | Use an in-memory generated ID for each task and store it with the task name. | Accepted for implementation planning |
| Medium | Storage failures | The architecture permits storage write failures, but the requirements do not define whether the UI reports them. | Keep the current session usable and render no false success; logging is optional. Do not block add/delete behavior. | Accepted for implementation planning |
| Low | Rendering | Task names must not be interpreted as HTML. | Use `textContent` or equivalent text-only DOM APIs. | Accepted for implementation planning |
| Low | Accessibility | Basic styling can accidentally obscure keyboard or screen-reader usability. | Use semantic controls, labels, visible focus styles, and a clear button purpose. | Accepted for implementation planning |
| Low | Browser scope | Persistence across tabs and devices is not specified. | Do not promise cross-tab or cross-device synchronization. | Accepted for implementation planning |

## Agreed Decisions

- Use one application-specific `localStorage` key: `copilotTodo.tasks.v1`.
- Store a JSON array of objects with `id` and `name` fields.
- Assign IDs with `crypto.randomUUID()` when available, with a simple timestamp-and-random fallback for older browsers.
- Validate the stored payload as an array and validate each item as an object with a non-empty string `name`; retain valid entries and discard malformed entries.
- Preserve each task's ID across reloads.
- Add/delete operations update in-memory state first, then attempt persistence.
- Storage read or write failure shall leave the application usable for the current session.
- Task names shall be rendered only as text.
- The UI shall use semantic HTML, visible keyboard focus, and accessible text labels.

## Architecture Changes Required

- No architecture component removal or replacement is required.
- The architecture shall explicitly treat `localStorage` as an optional durability layer rather than a mandatory runtime dependency.
- Implementation planning shall include browser-state restoration, malformed-data fallback, storage-write fallback, and text-safe rendering tests.

