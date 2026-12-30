# Requirements

## Source
- User request: comprehensive, repository-grounded newcomer guide in the root `README.md`.
- Ticket key: none supplied for this documentation change; do not invent one. Existing application/source history is context only and is not a ticket for this README work.
- Evidence reviewed: existing `README.md`, `AGENTS.md`, `docs/architecture.md`, `docs/WORKFLOW.md`, `docs/SETUP.md`, this requirements artifact and its template, `.env.example`, `.gitignore`, `package.json`, `src/app.js`, `src/index.html`, `src/styles.css`, `tests/app.test.js`, `mcp/README.md`, `mcp/server.py`, MCP helpers/dependencies, scripts, relevant `.github` instructions/agents/prompts/skill/hook files, and `docs/checkpoints/state.json`.
- Scope boundary: requirements for README documentation only. This Stage 1 task updates this requirements artifact; it does not edit the README, source, tests, checkpoint/state records, or later-stage artifacts.

## Functional Requirements
1. The root README shall serve as a comprehensive, actionable orientation for a newcomer, using repository evidence rather than assumptions or claims that conflict with files in the repository.
2. The README shall explain the application/framework structure accurately: the Todo UI is a static browser app using semantic HTML, CSS, and vanilla JavaScript; the repository also contains a Python FastMCP integration server. Do not describe the app as using a frontend framework that is not present.
3. The README shall describe the currently implemented Todo behavior and implementation status separately from the proposed architecture or deferred functionality. Current source evidence includes Add Task submission, task deletion, task-name trimming/blank rejection, DOM text rendering, localStorage load/save through `copilotTodo.tasks.v1`, styling, and persistence-failure fallback. Architecture proposal statements about ephemeral-only state/default styling must be identified as proposed target, not falsely reported as implemented.
4. The README shall explain the repository workflow and eight stages in order: Requirements, Architecture, Design Review, Implementation Planning, Implementation, Review, Verify, and PR. Explain stage artifacts/checkpoints, human approval gates, how the orchestrator and stage agents fit, and that PR creation is draft-only and requires the documented approval process.
5. The README shall explain repository status and remaining concepts using live checkpoint evidence where useful. Distinguish files/features implemented from work merely documented, proposed, pending, deferred, or out of scope. Identify the current checkpoint state as a snapshot and direct readers to `docs/checkpoints/state.json` and status tools for current status rather than treating an old snapshot as timeless.
6. The README shall explain error handling at both relevant levels: Todo input and browser-storage behavior; MCP request validation, bounded retries and permanent failures; stage-run recording, sanitized failures, retry limits, and blocked/approval outcomes. Do not imply all external integrations have succeeded or that retry is appropriate for permanent failures.
7. The README shall provide newcomer setup and validation instructions grounded in existing repository scripts and dependencies. Include the `npm test` command and existing MCP/configuration/HITL validation commands; describe required tools/environment variables and secret handling. Explain that the checked-in `.env.example` is a template for local `.env`, verify the required values, and explain safe configuration.
8. The README shall map the major root files and folders to their responsibilities, including `src/`, `tests/`, `mcp/`, `scripts/`, `docs/`, `docs/checkpoints/`, `docs/templates/`, `.github/`, `mcp.json`, `package.json`, and `AGENTS.md`, with links where helpful.
9. The README shall explain applicable accessibility and observability facts without overstating conformance: semantic form/label/list, live region and focus styling are present; stage state/run logs are workflow observability, and no Todo application telemetry requirement is evidenced.
10. The README shall identify unresolved decisions and remaining/proposed work explicitly, including the Confluence title-to-page-ID lookup gap and any mismatch between approved target architecture and current application behavior. Do not present deferred due dates, editing, completion, or persistence redesign as implemented unless source evidence proves it.

## Acceptance Criteria
- [ ] README-01: Root README introduces the project and explains both the minimal Todo application and the Agentic SDLC repository, using accurate descriptions of vanilla browser technologies and the local Python MCP server.
- [ ] README-02: README provides a clear map of major files/folders and explains where application code, tests, docs, checkpoints/templates, scripts, MCP integration, and Copilot workflow configuration fit.
- [ ] README-03: README explains current app behavior and project/workflow status, with implemented, proposed, deferred, and pending work visibly distinguished and no proposed architecture described as already implemented.
- [ ] README-04: README documents all eight workflow stages in sequence, their artifacts/checkpoints, human approval gates, stage ownership/orchestration, and the draft-only PR constraint.
- [ ] README-05: README covers app and workflow/MCP error behavior, including blank input, storage exceptions, input/URL validation, transient-only bounded retries, sanitized failure recording, and stop/blocked conditions for permanent errors or missing approvals.
- [ ] README-06: README includes reproducible newcomer setup and validation commands supported by the repository (including `npm test` and applicable MCP/HITL checks), states prerequisites and configuration requirements, and clearly warns against committing credentials.
- [ ] README-07: README describes accessibility and observability based on evidence, avoids unsupported accessibility or telemetry guarantees, and gives readers a way to inspect workflow status.
- [ ] README-08: README names unresolved decisions and remaining concepts explicitly, including Confluence page-title resolution and differences between current code and architecture proposal; it does not invent ticket IDs, integrations, or operation outcomes.
- [ ] README-09: Documentation remains newcomer-readable, internally consistent with repository files, and limited to documentation; no application behavior, code, tests, configuration, or later-stage artifacts are changed by the README update.
- [ ] README-10: Links and commands in the README point to existing repository paths/commands or are explicitly marked conditional; the README accurately explains the checked-in `.env.example` template and local `.env` setup.

## Non-Functional Requirements
- Security: README must not contain credentials, tokens, private URLs, or operational secrets. Direct credentials to environment variables/local `.env`, remind readers not to commit them, and describe read/write approval constraints accurately.
- Reliability: Setup and validation instructions must match checked-in scripts and package/dependency configuration. Describe retry policy as bounded and operation-specific; do not suggest retrying permanent failures or repeating uncertain side effects.
- Performance: No new runtime or performance requirement; README content should be scannable with headings, tables/lists, and concise command examples while retaining comprehensive detail.
- Accessibility: Document observed accessibility features without claiming formal conformance. Use readable structure and meaningful link text in the README.
- Observability: Explain `docs/checkpoints/state.json`, approval records, status/run scripts, and sanitized stage-run errors where relevant. Do not claim application telemetry exists.
- Compatibility: Documentation-only change; preserve existing application and workflow behavior.

## External Integrations
- Jira: README may explain the local Jira read/create MCP tool capabilities and required configuration. Do not create/update issues and do not claim a request succeeded without returned evidence.
- Confluence: README may explain page read/create tools, required configuration and approval gates. State that current read accepts a page ID and title-to-ID resolution is unresolved; do not create/update pages.
- GitHub: README may explain GitHub MCP registration/authentication and draft PR governance. No repository write, PR, branch, or GitHub operation is part of this documentation requirements task.
- Playwright: Explain its configured role in browser/UI verification only; do not imply it has been run for this request.

## Assumptions
- User-confirmed preferences: comprehensive detail; repository-grounded evidence; clearly distinguish implemented features from proposed/remaining items.
- User-confirmed constraints: no application behavior change; documentation-only README change.
- This request has no associated ticket key supplied. Existing Jira IDs in prior artifacts may be retained only when relevant and verifiable; do not manufacture a ticket for this documentation work.
- The checked-in `docs/checkpoints/state.json` is a repository snapshot; README status guidance should direct newcomers to the live state/checkpoint records rather than imply status never changes.
- Stage 1 output is limited to `docs/requirements.md` and a proposal for `docs/checkpoints/requirements-approval.md`. Do not create or alter an approval record, checkpoint state, README, or other later-stage artifact here.

## Existing Project Requirements Context (Preserved)

The following previously recorded project requirements remain context and are not new acceptance criteria or a new ticket for this README change. The README must distinguish these approved target behaviors from what the current source actually does.

- Existing active TODO source recorded in the prior artifact: Jira `EPMCDMETST-84156`, issue `14772902`, “Implement Core Features for the Simple TODO Application” (status recorded as Resolved). Its baseline requires adding via button/Enter, trimmed nonblank names, rejecting blank names, appending and clearing on success, deletion, and a flat unstyled list with standard buttons.
- Existing deferred source recorded in the prior artifact: Jira `EPMCDMETST-84151`, issue `14772797`, “Add Due Date to a Task” (status recorded as Resolved); due dates are deferred/superseded for the current cycle. Editing, completion, persistence, and advanced styling/responsive enhancements were also listed as out of scope in that baseline.
- Existing workflow requirements: source intake is selected through `input/user-story.md` and supports one of Jira key, Confluence page title, or plain text; missing/empty input blocks and there is no chat fallback; clarify before changing requirements and preserve unrelated requirements. Current Confluence reader is by page ID, leaving title resolution open.
- Existing approval/commit requirement: stage approval and explicit commit confirmation are separate; an approved stage alone must not trigger a commit; if authorized, a commit is stage-scoped; declining confirmation pauses progression. README should communicate gates where useful and not claim a commit occurred.
- Existing acceptance checklist remains part of project context: add by button/Enter; append and clear on valid add; reject blank input; trim names; delete selected task; retain the approved flat-list target. Do not imply this target currently matches all runtime details without checking source.

## Out of Scope
- Editing `README.md` in this requirements stage; the README change is the target of these requirements and belongs to a later explicitly authorized activity.
- Changes to source code, tests, application behavior, dependencies, MCP servers/configuration, secrets, workflow scripts, or external Jira/Confluence/GitHub state.
- Implementing proposed architecture changes such as removing localStorage, removing custom CSS, or migrating data.
- Implementing task editing, completion state, due dates, backend persistence, or new integrations.
- Creating or modifying approval records or advancing workflow state as part of this requirements artifact.

## Open Questions
- No blocking clarification remains: the user supplied the detail level, repository-evidence preference, implementation/proposal distinction, and documentation-only constraint.
- The Confluence title-to-page-ID lookup remains an existing project open item. README must disclose it rather than decide or implement a resolution.
- README content must avoid treating the current architecture proposal as code truth; any future resolution of the documented app/architecture mismatch requires a separate approved scope decision.
