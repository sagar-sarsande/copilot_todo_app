---
name: agentic-sdlc
description: 'Run the eight-stage Agentic SDLC workflow with requirements, architecture, design review, planning, implementation, review, verification, and PR artifacts. Use for implementing features through explicit human-in-the-loop checkpoints.'
argument-hint: 'Jira issue key or requirements source'
user-invocable: true
---

# Agentic SDLC Skill

Use this skill for the complete repository delivery workflow.

## Procedure

1. Ask at least 2 and no more than 4 focused clarifying questions for the Stage 1 input before writing or updating `docs/requirements.md`.
2. Wait for clarifying answers or an explicit approval to use assumptions, then write `docs/requirements.md`.
3. Stop and record requirements approval.
4. Design architecture and write `docs/architecture.md`.
5. Stop and record architecture approval.
6. Review design and write `docs/design-review.md`.
7. Stop and record design-review approval.
8. Plan implementation and write `docs/impl-plan.md`.
9. Stop and record planning approval.
10. Implement approved tasks and update plan evidence.
11. Stop and record implementation approval.
12. Run a structured peer review and write `docs/code-review.md`.
13. Stop and record review approval.
14. Run verification and write `docs/test-evidence.md`.
15. Stop and record verification approval.
16. Generate PR content and create a draft PR after PR approval.

## Resources

- [Approval script](../../../scripts/record-hitl-approval.ps1)
- [Checkpoint validator](../../../scripts/validate-hitl-chain.ps1)
