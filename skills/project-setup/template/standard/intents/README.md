# Intents

Each folder `I-NNN-<kebab>/` follows one change through the artifact chain:
`intent.md` (owner accepts) → `spec.md` (owner approves) → `plan.md` (owner approves) → PR.
Copy `docs/_templates/intent/` to start one. This table is the roadmap.
One agent owns an intent end to end (logic, UI, tests, CI/deploy it needs). Parallel work runs
across intents, one branch or worktree each, never across layers of the same intent.

| ID | Title | Domains | Stage | Status |
|---|---|---|---|---|

<!-- Stage: intent | spec | plan | build | done. Status: draft | accepted | approved | in-progress | done | rejected -->

## Parked
<!-- Ideas not scheduled yet: one line each, with a date. Promote one by creating an intent. -->
