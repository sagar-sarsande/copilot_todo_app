# Design Review

## Review Outcome
- Status: approved
- Scope: README documentation architecture
- Requirement source: docs/requirements.md
- Architecture source: docs/architecture.md

## Findings

| Severity | Area | Finding | Recommendation | Decision |
|---|---|---|---|---|
| Medium | Evidence accuracy | The README could confuse current Todo source behavior with earlier architecture proposals. | Add explicit labels for implemented, approved target, deferred, pending, blocked, and unresolved content. | Approved |
| Medium | Repository map | A large file/folder table could become stale or duplicate mutable status. | Link to existing paths, map responsibilities once, and link mutable workflow state to checkpoints and scripts. | Approved |
| Medium | Error handling | Browser, MCP, and workflow failures have different retry and approval semantics. | Use separate subsections and prohibit retries for permanent, permission, invalid-input, and ambiguous side-effect failures. | Approved |
| Medium | External integrations | Setup documentation could imply that Jira, Confluence, GitHub, or Playwright operations succeeded. | Describe configured capabilities only; report no external operation result without a returned URL or ID. | Approved |
| Low | Accessibility claims | Existing semantic markup does not prove formal accessibility conformance. | Document only observed HTML, live-region, label, button, and focus styling behavior. | Approved |
| Low | Validation scope | The README could present validation commands as having already passed. | Present commands as reproducible checks and point to docs/test-evidence.md for recorded evidence. | Approved |
| Low | Current status | docs/checkpoints/state.json is a snapshot and can become stale. | Direct readers to the live state file and status script rather than claiming timeless status. | Approved |
| Low | Confluence intake | The MCP reader accepts a page ID, while title lookup remains unresolved. | State the gap explicitly and do not document a guessed title-to-ID mechanism. | Approved |

## Agreed Decisions

- README.md will introduce both the static Todo application and the Agentic SDLC framework.
- The application section will describe vanilla HTML, CSS, and JavaScript, with localStorage, trimming, blank rejection, deletion, and the storage-failure fallback as implemented behavior.
- The README will distinguish current runtime evidence from earlier architecture proposals, deferred features, pending stages, and unresolved decisions.
- The workflow section will list Requirements, Architecture, Design Review, Implementation Planning, Implementation, Review, Verify, and PR in order, including artifact and approval gates.
- The error-handling section will cover Todo input/storage behavior, MCP validation and retry boundaries, stage-run sanitization, approval blockage, and draft-PR constraints.
- The setup section will use existing package, virtual-environment, `.env.example`, MCP, JSON, HITL, and test commands.
- The README will not claim formal accessibility or telemetry conformance, external operation success, or Confluence title resolution.
- Mutable status belongs in docs/checkpoints/state.json and checkpoint Markdown; the README will link readers to those sources.
- All links must point to existing repository paths or be clearly marked conditional.

## Architecture Changes Required

- No change is required to the approved README architecture.
- The implementation stage must preserve the status-label model and separate implemented behavior from proposals and unresolved decisions.
- The implementation stage must avoid duplicate mutable status snapshots and must verify every relative link and command.
- A separate implementation-plan approval is required before editing README.md.

