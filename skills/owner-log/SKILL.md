---
name: owner-log
description: "Owns the write-back rule: whatever a conversation concludes (decision, term, fact, fix, question, idea, task) goes in the same turn into the one project document where that kind of fact lives - including the ADR bar (hard to reverse + surprising + real trade-off). Use whenever the owner decides, corrects or explains something that should outlive the session, when a non-obvious bug is fixed, at session end, and for handoffs (\"continue where we left off\", passing work to another agent or session, a context limit approaching). Not for how to write prose or comments (docs-and-comments) or creating the doc skeleton (project-setup)."
---

# owner-log: write it where it lives

The owner doesn't write docs and doesn't want to repeat themselves. So every
conclusion is written down **in the same turn**, in its **one home**. Other places
link to it. Git records who and when, so there's no diary and no transcript.

## Routing
| Concluded | Home (standard/full tier) | Quick tier |
|---|---|---|
| Hard to reverse + surprising + a real trade-off | new `docs/adr/NNNN-*.md` (a change: new ADR, old one superseded) | same |
| Decision inside a feature | the intent's `spec.md` (Decisions) or `plan.md` | `SPEC.md` §5 |
| Change to what we build or why | `intent.md`, or a new intent | `SPEC.md` §1 |
| Domain term | `GLOSSARY.md` (see domain-modeling) | same |
| How the system works now | `docs/reference/*` | README |
| Why it's designed this way (below the ADR bar) | `docs/explanation/*` | README |
| Repeatable procedure | `docs/how-to/*` | README |
| Rule for how agents work here (incl. owner preferences about the work) | `AGENTS.md`, or `.claude/rules/<scope>.md` with `paths:` | `AGENTS.md` |
| Non-obvious problem and its fix | `docs/how-to/troubleshooting/<area>.md` | `TROUBLESHOOTING.md` |
| What shipped | one line in `CHANGELOG.md`: `- **<domain>:** … ([I-NNN](…))` | same |
| Open question | the intent's Open questions; a cross-cutting one goes in `HANDOFF.md` Open | `SPEC.md` §4 |
| Next action | a task in `plan.md`; otherwise `HANDOFF.md` | `SPEC.md` §3 |
| Unscheduled idea | `intents/README.md` → Parked | `HANDOFF.md` |
| Where we stand | `HANDOFF.md`, rewritten (≤ 60 lines) | same |

**The ADR bar** (all three: hard to reverse, surprising without context, a real trade-off). Also:
- **One decision per ADR**; sub-decisions of one aggregate are fine, unrelated bundles are not.
- **Two-way doors** (tool versions, CI layout, coverage settings) go to explanation or reference, not an ADR.
- **Gotchas** go to troubleshooting and **investigations** to explanation; the ADR only links to them.
- **Accepted risks** go to the threat model (`docs/explanation/threat-model.md`), not into an ADR's consequences.
- **Installed but undecided** is an open question, not a decision.
- About one page; the 1-3 sentence decision paragraph alone is a complete ADR.

A project without this layout: use the closest existing home. If there's
none, ask the owner once and suggest `/project-setup`.

## How to write
- **Edit, don't append**, when the fact already has an entry: update it, or
  mark it superseded and link the new one.
- **One home.** If you're about to write the same fact a second time, link instead.
- **Present truth only** in reference/AGENTS.md. History lives in git; the why lives in ADRs.
- In a one-line reply, mention what you wrote where: "→ ADR-0007, GLOSSARY: *Order*".
- Never record secrets, credentials, or personal details unrelated to the project.

## Troubleshooting entries (evidence, not recipes)
Format: the project's `docs/_templates/troubleshooting.md` (source: `~/.claude/skills/project-setup/template/standard/docs/_templates/troubleshooting.md`)
(Status, Verified with versions, Symptom, **Confirm**, Cause, Fix, Applies when,
Why it recurs + prevention, Rejected). Bar: misleading symptom, non-obvious cause,
or likely to recur.

When an error matches an entry: treat it as a **hypothesis**. Run **Confirm**,
compare **Applies when** with today's versions, call a workaround a workaround,
then refresh **Verified** or mark the entry superseded/obsolete. Never apply a recorded fix blind.

## Session end, handoffs and long sessions
Rewrite `HANDOFF.md` (Now · Recently changed · Open · Stopped at), and commit the doc edits with the code they explain. The same rules hold when work passes to another agent or a later session (this absorbed the old context-handoff skill):

1. **Write as you go**, not at the end: by the handoff moment the context may already be truncated. Design long work as if the session could die at any step.
2. **Done means verified.** In HANDOFF.md and plan.md, keep done-and-verified (with the test or command) apart from done-but-unverified and not started.
3. **The receiver re-runs the evidence** for "done" claims before building on them; an unverified handoff compounds errors.
4. **Copy contracts, never paraphrase them**: requirements, invariants and done-criteria are linked or quoted from spec.md; paraphrase is where they drift one synonym per hop.
5. **Keep exact identifiers**: `src/config/loader.ts:47`, the exact error text, versions. "The config file" is unfindable next session.
6. **Gotchas are the most valuable part**: each time-costing surprise goes to troubleshooting (or AGENTS.md if it's a rule), so it isn't re-derived at full price.
7. **Restart at a milestone, not at the limit**: when the session repeats mistakes or forgets decisions, rewrite HANDOFF.md and start fresh; a fresh session with good files beats a bloated one.

