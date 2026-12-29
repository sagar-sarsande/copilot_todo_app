---

# Requirements

## Active Source Traceability
- Jira key: `EPMCDMETST-84156` (selected in `input/user-story.md`)
- Jira issue ID: `14772902` (returned issue ID)
- Summary: Implement Core Features for the Simple TODO Application
- Status: Resolved

## Functional Requirements: Simple TODO Baseline
1. A user can add a task using the Add Task button or by pressing Enter.
2. A successful task addition appends the task at the bottom of the flat task list and clears the input.
3. Empty or whitespace-only task input is rejected and does not add a task.
4. Surrounding whitespace is trimmed from a nonblank task name before it is added.
5. A user can delete the selected task.
6. Tasks are displayed in a flat, unstyled list with standard buttons.

## Acceptance Criteria: Simple TODO Baseline
- [ ] A nonblank task can be added using Add Task or Enter.
- [ ] A successfully added task appears at the bottom of the flat list and the input is cleared.
- [ ] Empty or whitespace-only input does not add a task.
- [ ] Surrounding whitespace is removed from a nonblank task name before display.
- [ ] Deleting a task removes the selected task.
- [ ] The task list is flat and unstyled, and its actions use standard buttons.

## Out of Scope: Current Cycle
- Due dates (deferred/superseded by the current baseline).
- Task completion and editing existing tasks.
- `localStorage` or backend persistence.
- Advanced styling and responsive enhancements.

## Superseded / Deferred Source Traceability
- Jira key: `EPMCDMETST-84151`
- Jira issue ID: `14772797`
- Summary: Add Due Date to a Task
- Status: Resolved
- This earlier ticket is superseded/deferred for the current cycle by `EPMCDMETST-84156`; its due-date requirements are not active scope.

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
