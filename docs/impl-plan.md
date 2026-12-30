# Implementation Plan

## Scope

Implement only the approved newcomer-guide documentation in the root `README.md`. This implementation will not change application source, tests, dependencies, MCP configuration, secrets, approval files, checkpoint state, or external systems. Every task maps to `docs/requirements.md` acceptance IDs README-01 through README-10; no Jira ticket key was supplied, so no ticket is invented.

## Dependency-Ordered Tasks

| Order | Task | Dependencies | File scope | Acceptance checks | Verification | Jira ticket mapping | Risk / status |
|---:|---|---|---|---|---|---|---|
| 1 | Establish the README baseline, title, and project orientation. | Approved requirements, architecture, and design review | `README.md` only | Identifies both the static Todo browser app and the Agentic SDLC repository. Describes HTML/CSS/vanilla JavaScript and the separate local Python FastMCP server accurately; no framework or backend Todo service is implied. | Trace wording against `src/`, `mcp/server.py`, and `docs/requirements.md`. | None supplied; README-01, README-09 | Low; pending |
| 2 | Add an explicit status-label model and live-status links. | Task 1 | `README.md` only | Defines Implemented, Approved proposal/target, Deferred/out of scope, Pending/blocked, and Unresolved. Links readers to `docs/checkpoints/state.json`, `docs/checkpoints/`, and `scripts/agent-status.ps1` without claiming the snapshot is timeless. | Confirm labels and links; inspect state and checkpoint documentation. | None supplied; README-03, README-05, README-07, README-08 | Medium: mutable status could drift; link rather than duplicate |
| 3 | Document currently implemented Todo behavior and evidence. | Tasks 1-2 | `README.md` only | States supported behavior: add, trimming, blank rejection, text-safe rendering, deletion, `copilotTodo.tasks.v1` load/save, styling, and storage-failure fallback. Documents observed semantic markup, live-region, and focus styling without claiming formal accessibility conformance. | Compare with `src/index.html`, `src/app.js`, `src/styles.css`, and `tests/app.test.js`; run `npm test`. | None supplied; README-01, README-03, README-07 | Medium: proposal may be confused with implementation |
| 4 | Separate approved target/proposed architecture from current runtime behavior. | Tasks 2-3 | `README.md` only | Explicitly labels earlier ephemeral-state/default-presentation claims as proposed/target. Notes current localStorage and custom CSS. Keeps due dates, editing, completion, backend persistence, persistence redesign, and advanced/responsive redesign deferred/out of scope. | Text review against `docs/architecture.md`, `docs/requirements.md`, `src/app.js`, and `src/styles.css`. | None supplied; README-03, README-08 | Medium: source/proposal mismatch must remain explicit |
| 5 | Add a major repository and folder responsibility map. | Task 1 | `README.md` only | Covers `src/`, `tests/`, `mcp/`, `scripts/`, `docs/`, `docs/checkpoints/`, `docs/templates/`, `.github/`, `mcp.json`, `package.json`, and `AGENTS.md` with meaningful relative links. | Enumerate required paths and verify every link exists. | None supplied; README-02, README-10 | Low: stale or broken relative links |
| 6 | Document the eight-stage workflow and approval/commit/PR gates. | Tasks 1-2 | `README.md` only | Lists Requirements, Architecture, Design Review, Implementation Planning, Implementation, Review, Verify, and PR in order. Explains artifacts, orchestrator/stage agents, approvals, separate commit confirmation, and draft-only PR governance. | Compare with `docs/WORKFLOW.md`, `AGENTS.md`, `.github/`, and `docs/checkpoints/README.md`. | None supplied; README-04 | Medium: must not imply an approval or commit occurred |
| 7 | Document newcomer setup and secret-safe MCP/Todo prerequisites. | Tasks 1-5 | `README.md` only | States prerequisites and `.env.example` as a template for local `.env`. Covers required Jira/Confluence variables, least-permission intent, safe shell loading, `.gitignore`, and credential warnings. Identifies GitHub authentication as MCP-client managed. | Cross-check `docs/SETUP.md`, `.env.example`, `.gitignore`, `mcp.json`, and `mcp/README.md`; verify no secret or private URL is added. | None supplied; README-06, README-10 | High: credential or private-URL leakage |
| 8 | Document reproducible validation commands and limits. | Tasks 5-7 | `README.md` only | Includes `npm test`, JSON parsing checks for `mcp.json` and the HITL hook, Python compile check when a virtual environment exists, `validate-hitl-chain.ps1`, and `agent-status.ps1`. States MCP/Playwright are conditional and no success is claimed without returned evidence. | Run supported local checks; confirm command and file references exist. Report `npm test` failures rather than rewriting them as success. | None supplied; README-06, README-07, README-09, README-10 | Medium: tools or test environment may be unavailable |
| 9 | Add separate application, MCP, and workflow error guidance. | Tasks 3-8 | `README.md` only | Todo section covers blank input and storage fallback. MCP section covers request/URL/ID validation, bounded transient-only retry, permanent-failure stop, and side-effect reconciliation. Workflow section covers sanitized stage-run failures, attempt limits, approval blocks, and draft-PR conditions. | Cross-check `src/app.js`, `tests/app.test.js`, `AGENTS.md`, `mcp/validation.py`, `mcp/README.md`, and retry tests. | None supplied; README-05 | Medium: retry semantics must not be overstated |
| 10 | Document unresolved decisions and remaining concepts. | Tasks 2-4 and 6 | `README.md` only | Explicitly identifies Confluence title-to-page-ID resolution as unresolved and does not invent a lookup mechanism. Identifies persistence redesign and editing/completion/due-date scope as deferred/pending where applicable. | Match `docs/requirements.md`, `docs/architecture.md`, and `docs/design-review.md`. | None supplied; README-08 | Low; documentation only |
| 11 | Perform README completeness, link, command, secret, and traceability review. | Tasks 1-10 | `README.md` only | README-01 through README-10 are represented. Relative links and commands exist or are explicitly conditional. No credential, private URL, ticket, external result, source change, test change, or checkpoint-state change is introduced. | Run `npm test`; run applicable JSON/HITL checks; enumerate and verify README links; inspect README-only diff before implementation approval. | None supplied; README-09, README-10 | Medium: documentation-only scope must be preserved |

## Blocked Tasks

- **Human planning approval:** advancing to README implementation is blocked until `docs/checkpoints/planning-approval.md` has an approved human decision. This planning task will not create or update that file.
- **Live external validation:** Jira, Confluence, GitHub, and Playwright operations are blocked/conditional because no external operation is required or approved for this README work. The README will describe capabilities only and will not claim success.
- **Confluence title-to-page-ID resolution:** disclose the gap; do not implement or guess a lookup mechanism.
- **Application behavior changes:** editing, completion, due dates, backend persistence, localStorage redesign, and architecture-mismatch resolution require separate approved scope.

## Rollback and Recovery

- The implementation stage should change only `README.md`.
- If review or verification fails, revert only README edits and preserve unrelated repository files.
- Permanent validation or approval failures stop the stage. Retry only transient infrastructure failures under the repository retry policy; do not repeat uncertain side-effecting operations.

## Unresolved Decisions

1. No Jira ticket key is supplied; use README requirement IDs instead of inventing a ticket.
2. Confluence MCP reads accept a page ID; title-to-page-ID lookup is not defined.
3. Current Todo source persists to `copilotTodo.tasks.v1` and uses custom CSS, while an earlier architecture proposal described ephemeral state and default presentation. The README must label this mismatch, not change runtime behavior.
4. The `planning-approval.md` decision is required before implementation. This plan does not create or approve that file.

## Proposed Planning Approval

The human approval record for the next gate should use this shape only, after human review:

```markdown
# Approval: planning
- Status: approved
- Human: <name or identifier>
- Timestamp: <ISO-8601>
- Decision: Implementation plan accepted
- Conditions: Implement the README only; preserve documentation-only scope
```

## Verification Summary

The plan is complete when it contains dependency-ordered README tasks, requirement traceability, file scope, acceptance checks, verification, and risk/status for every task; blocked and unresolved items are explicit; and no application behavior or checkpoint/state file was changed.
