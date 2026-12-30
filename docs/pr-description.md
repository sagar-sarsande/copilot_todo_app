## Summary

This draft PR updates the root README into a comprehensive newcomer guide for both the Todo application and the Agentic SDLC framework. It also preserves the repository workflow documentation, approval checkpoints, review findings, implementation plan, and verification evidence.

## Draft PR

- PR: https://github.com/sagar-sarsande/copilot_todo_app/pull/1
- Mode: draft
- Status: not ready for review

## Changes Made

- Added framework/application orientation and a repository folder responsibility map.
- Documented implemented Todo behavior separately from approved proposals and deferred work.
- Added the eight-stage workflow, human approval gates, commit/PR boundaries, and draft-PR constraint.
- Added setup, validation, MCP, browser-storage, retry, transient/permanent failure, and stage-run error handling.
- Documented unresolved decisions, remaining concepts, traceability, and live workflow-status sources.
- Added or updated the SDLC stage artifacts and approvals required for this documentation change.

## Test Evidence

- `npm test`: 8/8 tests passed.
- Mocked MCP retry suite: 13 tests passed.
- `mcp.json` and `.github/hooks/agentic-sdlc.json`: valid JSON.
- MCP virtual-environment compile: passed.
- `validate-hitl-chain.ps1`: passed.
- `agent-status.ps1`: live status inspected.
- README relative-link and fragment checks: 64 local links and 3 fragments checked; no missing targets.
- Final secret-scope and README whitespace checks: passed.
- Full verification details are recorded in `docs/test-evidence.md`.

## Known Limitations

- This PR does not change Todo runtime behavior.
- No live Jira, Confluence, GitHub, or Playwright operation is claimed.
- Confluence title-to-page-ID lookup remains unresolved.
- Persistence redesign, editing, completion, due dates, and advanced styling remain deferred.
- The static link and secret checks do not replace a human documentation review.

## Reviewer Checklist

- [ ] Confirm the README accurately distinguishes implemented behavior from proposals and deferred work.
- [ ] Confirm the repository map and workflow section match current files and gate requirements.
- [ ] Confirm setup and validation commands point to existing repository tools and paths.
- [ ] Confirm error-handling sections accurately describe Todo, MCP, retry, and approval behavior.
- [ ] Run `npm test` and confirm all 8 tests pass.
- [ ] Confirm no credentials or private URLs are included.
- [ ] Confirm this remains a draft PR and is not marked ready.
