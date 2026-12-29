Refere JIRA story for the requirement
JIRA key = "EPMCDMETST-84151"

---

## Agentic SDLC Workflow Requirements

### Functional Requirements
- Before the requirements stage, the user populates `input/user-story.md`. The requirements stage reads that file and asks 2-3 focused clarifying questions before writing or updating requirements.
- If `input/user-story.md` is missing or empty, stop and request that the user populate it. Do not use chat as a fallback source.
- Revise only existing requirements related to the supplied story. Preserve unrelated requirements. If the requested change conflicts with existing requirements, ask the user how to resolve the conflict before changing them.
- After each stage approval, ask separately for explicit commit confirmation. Stage approval alone must never trigger a commit.
- After explicit confirmation, create one commit for that approved stage, containing only its artifact, approval/checkpoint, central state/run record, and stage-owned code or tests.

### Acceptance Criteria
- [ ] The requirements stage reads `input/user-story.md` and asks 2-3 focused clarifying questions before writing or updating requirements.
- [ ] If the input file is missing or empty, the stage stops and asks the user to populate it; it does not fall back to chat.
- [ ] Only requirements related to the supplied story are revised; conflicts are referred to the user before changes are made.
- [ ] Stage approval is followed by a separate explicit commit-confirmation prompt; without confirmation, no commit is created.
- [ ] After confirmation, one stage-scoped commit contains only eligible stage-owned changes. Unrelated files/hunks and secrets are excluded.
- [ ] Declining commit confirmation pauses workflow progression until the decision is resolved.
- [ ] No external Jira or Confluence calls are made or required.

### Security and Scope Constraints
- Never commit unrelated files or hunks, or any secret files or hunks.
- Do not commit without separate explicit confirmation after stage approval.
- Limit a stage commit to that stage's artifact, approval/checkpoint, central state/run record, and stage-owned code/tests.

### Assumptions
- Declining commit confirmation pauses progression at that stage until resolved.

### Out of Scope
- Automatic commits on stage approval and external Jira/Confluence operations.
