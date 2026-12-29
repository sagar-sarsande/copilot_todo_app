Refere JIRA story for the requirement
JIRA key = "EPMCDMETST-84151"

---

# Requirements

## Source Traceability
- Jira key: `EPMCDMETST-84151`
- Jira issue ID: `14772797` (returned issue ID)
- Summary: Add Due Date to a Task
- Status: Resolved
- Source content: users can create a task with date `2026-01-15` and see that date, or create one without a date and see no due date. User clarifications below are included.

## Functional Requirements: Task Due Date
1. A task may be created with or without a due date.
2. A due date is a date-only value in `YYYY-MM-DD` format, with no time zone.
3. When a task is created with a due date, the date is shown; when created without one, no due date is shown.
4. A user can change or clear a task's due date after creation.
5. Existing saved tasks without due dates remain valid.

## Acceptance Criteria: Task Due Date
- [ ] Creating a task with due date `2026-01-15` displays `2026-01-15`.
- [ ] Creating a task without a due date displays no due date.
- [ ] Due dates use date-only `YYYY-MM-DD` values and have no time zone.
- [ ] A user can change a due date after task creation.
- [ ] A user can clear a due date after task creation.
- [ ] Existing saved tasks that have no due date remain valid.

## Requirements-Stage Source Intake
### Functional Requirements
- Before the requirements stage, the user populates `input/user-story.md`. It selects exactly one source type: Jira key, Confluence page title, or plain text.
- The requirements stage reads the file and fetches or reads the selected source. After reading it, ask 2-3 focused, story-specific clarifying questions before writing or updating requirements.
- If `input/user-story.md` is missing or empty, stop and request user input. Do not use chat as a fallback source.
- Revise only existing requirements related to the selected source. Preserve unrelated requirements. If the requested change conflicts with existing requirements, ask the user how to resolve the conflict before changing them.

### Acceptance Criteria
- [ ] The source file selects exactly one supported source type: Jira key, Confluence page title, or plain text.
- [ ] The requirements stage reads the selected source and then asks 2-3 story-specific clarifying questions before writing or updating requirements.
- [ ] A missing or empty `input/user-story.md` stops the stage with a request for user input; chat is not used as fallback.
- [ ] Only related existing requirements are revised; conflicts are presented to the user before changes are made.

## Agentic SDLC Approval and Commit Policy
### Functional Requirements
- After each stage approval, ask separately for explicit commit confirmation. Stage approval alone must never trigger a commit.
- After explicit confirmation, create one commit for that approved stage, containing only that stage's artifact, approval/checkpoint, central state/run record, and stage-owned code or tests.
- Leave unrelated files and hunks untouched. Never include secrets.
- If commit confirmation is declined, pause workflow progression until the decision is resolved.

### Acceptance Criteria
- [ ] Stage approval is followed by a separate explicit commit-confirmation prompt; without confirmation, no commit is created.
- [ ] After confirmation, one stage-scoped commit contains only eligible stage-owned changes; unrelated files/hunks and secrets are excluded.
- [ ] Declining commit confirmation pauses progression until resolved.

## External Systems and Constraints
- Source retrieval is read-only. Do not make Jira or Confluence writes.
- Current MCP supports Jira issue reads by key and Confluence page reads by page ID. Resolving a selected Confluence page title to a page ID is an architecture requirement/open item.

## Open Items
- Define how the requirements workflow resolves a Confluence page title to a page ID using the available MCP capabilities.
