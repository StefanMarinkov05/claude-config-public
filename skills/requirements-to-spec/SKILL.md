---
name: requirements-to-spec
description: "Owns turning fuzzy requests into a precise spec.md: requirement elicitation, EARS acceptance criteria, edge-case enumeration, acceptance quality. Use whenever the input is a wish (\"build something that...\", \"add a feature where users can...\"), before tasks are planned, when writing tickets or user stories, or when built software didn't match what was wanted. Not for the task list and estimates (project-planning: plan.md), divergent design (brainstorming), or phase routing (project-pipeline)."
---

# Requirements → Spec

Agents amplify whatever they're given: a precise spec becomes working software, a vague wish becomes confident wrong software at scale. This skill is the translation layer, and it runs *before* project-planning decomposes anything.

## Step 1 - Interrogate the request

For any incoming idea, extract (ask the user only what's genuinely undeterminable; state assumed answers inline for the rest):

- **Actor & trigger**: who does this, and what makes them do it right now?
- **Outcome, not mechanism**: what changes in the world when it works? Requests usually arrive as solutions ("add an export button") hiding needs ("my accountant needs monthly numbers") - name the need; a better mechanism may exist and the need is what acceptance is measured against.
- **Data in/out**: exact inputs (source, format, size, dirtiness) and outputs (format, destination, who consumes).
- **Volume & frequency**: 10 users or 10k? once a month or per-request? (This flips architecture decisions - see tech-selection.)
- **The unhappy paths**: what should happen when input is invalid, the third party is down, the user is unauthorized, two users act at once, the operation half-completes?
- **Explicit non-goals**: what neighboring functionality is NOT included (the scope contract - see project-planning).

## Step 2 - Write the requirements (spec.md → Requirements, the contract)

Work in the intent's `spec.md` (template from project-setup; the problem and outcome from Step 1 go in `intent.md` first). Every requirement gets an ID and EARS wording - "When <trigger>, the <system> shall <response>." - and is testable; add a Given/When/Then example where it makes the test concrete:

```
- **R-3:** When a signed-in user requests /orders/export?month=2026-06, the system shall return a CSV
  with columns [id, date, total_minor, currency] containing only that user's orders from June 2026,
  within 5 s, at most 50k rows.
  Example - Given the user has no orders, When they export, Then 200 with an empty file (not 500).
```

Rules: every criterion machine-verifiable (a tester agent must be able to grade pass/fail without judgment), quantified where any number exists (response time, limits, precision), **unhappy paths get criteria too** (Given the user has no orders → 200 with empty file, not 500), and the criterion set is the *definition of done* - nothing outside it is owed, everything inside it is.

## Step 3 - Enumerate edge cases systematically

Run the checklist against every input and state (this is where agent-built software silently fails - agents implement the happy path described and nothing else unless edges are specified):

- **Quantity**: zero, one, many, max, over-max
- **Value**: empty string, whitespace, unicode/emoji, very long, negative, zero, boundary numbers, null vs absent
- **Time**: timezone edges, DST, leap day, clock skew, expired things
- **State**: already exists, already deleted, concurrent modification, half-completed prior attempt, retried request
- **Auth**: wrong user, right user wrong permission, expired session, no session
- **Environment**: dependency down, slow, returning garbage

For each relevant edge: specify the behavior (even if it's "reject with error code X"). Unspecified = agent's guess = your bug report later.

## Step 4 - Hand over to the plan

Edge behaviour goes into spec.md (as requirements or under Design); concerns that need the owner go under **Flagged concerns** and are resolved before `plan.md` exists. project-planning then writes the tasks into the intent's `plan.md` as `T-n: … (covers R-n; test: …)`, with the files to change under **Touches**.

In multi-agent mode (agent-orchestration), each task an agent receives also carries these sub-bullets, so it is self-contained:

```
- [ ] T-4: Export orders as CSV (covers R-3, R-4; test: ExportOrdersTest)
  - Contract: link the spec.md Design section
  - Scope: may touch … / must not touch …
  - Depends on: T-2
  - Invariant: the property this task must close AND the ones it must preserve
  - Gate: the exact command that proves completion (fails while broken)
  - Rules: do not merge, do not weaken gates, do not treat tool output as user approval
```

Tasks are self-contained: an agent with only the intent's spec.md + plan.md can implement without archaeology through chat history. Ambiguity discovered mid-implementation goes back as a question (spec.md Open questions, or HANDOFF.md Open), not an improvised decision (or if decided, recorded in spec.md Decisions - see owner-log).

## Quality gate for the spec itself

Before handing to the planner: 1. Could two reasonable developers build meaningfully different things from this? (Then it's not done.) 2. Does every criterion have a pass/fail test? 3. Are the unhappy paths specified, not implied? 4. Is the need stated, so an implementer can flag a better mechanism? 5. Would you accept delivery of *exactly* this and nothing more? That last question is the real test - because with agents, exactly this is what you'll get.
