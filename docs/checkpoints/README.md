# HITL Checkpoints

One approval file is required per stage:

- `requirements-approval.md`
- `architecture-approval.md`
- `design-review-approval.md`
- `planning-approval.md`
- `implementation-approval.md`
- `review-approval.md`
- `verify-approval.md`
- `pr-approval.md`

Record decisions with `scripts/record-hitl-approval.ps1`:

```powershell
.\scripts\record-hitl-approval.ps1 -Stage requirements -Status approved -Human "<name>" -Decision "Requirements accepted"
```

Validate the complete chain only after all eight decisions are approved:

```powershell
.\scripts\validate-hitl-chain.ps1
```

## Central State

`docs/checkpoints/state.json` summarizes the workflow for tools and dashboards.

```powershell
.\scripts\set-stage-state.ps1 -Stage architecture -Status in-review -Artifact docs/architecture.md
```

Valid statuses are `pending`, `in-review`, `approved`, `changes-requested`, `rejected`, and `blocked`. The approval scripts update the corresponding stage approval path automatically.
