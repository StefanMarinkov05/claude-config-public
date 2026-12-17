# {{PROJECT_NAME}}

{{DESCRIPTION}}

<!-- Only rules that change what an agent does belong here (under 200 lines).
     No file maps, stack tours or framework defaults: the code is read fresh. -->

## Read first
- `HANDOFF.md`: always, at session start. It says where the work stands.
<!--if:quick-->
- `SPEC.md`: before building. It holds the intent, requirements, plan and tasks.
- `TROUBLESHOOTING.md` (if present): on any error or failing check, before investigating.
<!--endif-->
<!--if:standard,full-->
- The active intent's `plan.md` (`intents/I-NNN-*/`): before building.
- `docs/how-to/troubleshooting/` (if present): on any error or failing check, before investigating.
<!--endif-->
- `GLOSSARY.md`: when naming a domain concept. Use its terms, not the `_Avoid_` ones.
- `docs/adr/` (if present): before changing anything an ADR covers.

## Commands
<!-- Filled in at setup. Only commands whose use isn't obvious from the manifests. -->

## Workflow: intent → spec → plan → code
<!--if:quick-->
- `SPEC.md` holds all four sections. The owner approves Intent, then Spec, then Plan, before code.
- When the project outgrows one file (more than ~5 changes or several features), run `/project-setup` with tier standard.
<!--endif-->
<!--if:standard,full-->
- New work starts as `intents/I-NNN-<kebab>/intent.md`. The owner accepts it before any spec is written.
- `spec.md` (requirements with IDs + design + flagged concerns): the owner approves it before planning.
- `plan.md` (from plan mode; each task names its test and the requirement IDs it covers): the owner approves it before code.
- A PR links its intent and plan. The diff should match `plan.md`; when it can't, update `plan.md` first.
<!--endif-->

## Write-back rule: nothing concluded in a chat gets lost
Write each conclusion, **in the same turn**, into the one document where that kind of fact lives.
No transcripts and no duplicates: link to the home instead.

| Concluded | Home |
|---|---|
| Hard-to-reverse, surprising decision with a real trade-off | new `docs/adr/NNNN-*.md` |
<!--if:quick-->
| Decision, scope change, open question, task | the matching section of `SPEC.md` |
<!--endif-->
<!--if:standard,full-->
| Decision inside a feature | that intent's `spec.md` or `plan.md` |
| Change to what we build or why | `intent.md`, or a new intent |
<!--endif-->
| Domain term | `GLOSSARY.md` |
<!--if:standard,full-->
| How the system works now | `docs/reference/*` |
| Why it is designed this way (below the ADR bar) | `docs/explanation/*` |
| Repeatable procedure | `docs/how-to/*` |
<!--endif-->
| Rule for how agents work here | this file, or `.claude/rules/<scope>.md` if it is path-specific |
<!--if:quick-->
| Non-obvious problem and its fix | `TROUBLESHOOTING.md` |
<!--endif-->
<!--if:standard,full-->
| Non-obvious problem and its fix | `docs/how-to/troubleshooting/<area>.md` |
<!--endif-->
| What shipped | one line in `CHANGELOG.md`: `- **<domain>:** … ([I-NNN](…))` |
<!--if:standard,full-->
| Open question / next action | the intent's Open questions / a task in `plan.md`; otherwise `HANDOFF.md` |
| Unscheduled idea | "Parked" in `intents/README.md` |
<!--endif-->
| Where we stand | `HANDOFF.md` (rewrite it; don't append) |

<!--if:standard,full-->
New document: copy its template from `docs/_templates/` (index: `docs/README.md` → Templates); create the target folder if it doesn't exist yet.
<!--endif-->

## Troubleshooting entries are evidence, not recipes
A matching entry is a hypothesis. Run its **Confirm** check and compare **Applies when** with the current versions before you apply its fix.
If the fix is a workaround, say so. Afterwards refresh **Verified**, or mark the entry superseded/obsolete.

## Session end
Rewrite `HANDOFF.md`. Commit the doc edits together with the code they explain. No AI attribution in commits.
