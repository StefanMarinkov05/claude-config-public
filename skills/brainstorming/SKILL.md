---
name: brainstorming
description: "Owns the divergence step: turning a raw idea into an approved design (options, prior art, the riskiest assumption) before specs or code. Use at the start of creative or build work when the request arrives as a wish - \"I have an idea\", \"I want to build\", \"let's add\". Not for routing a whole build (project-pipeline), stress-testing a finished design (grilling), writing spec.md (requirements-to-spec), or deep literature research (source-research, which it calls in light mode)."
---

# Brainstorming: Idea → Approved Design

Grilling stress-tests a plan that exists; brainstorming creates the plan. Divergence first (options), convergence second (design), approval always - before any implementation action.

## Hard gate

No implementation skill, no code, no scaffolding until a design has been presented and the user approved it. This applies regardless of perceived simplicity - "too simple to need a design" is the anti-pattern: simple projects are where unexamined assumptions burn the most work. For truly simple things the design is three sentences; it still gets presented.

## Procedure

1. **Explore context first** - files, docs, recent commits, existing conventions. Questions the codebase can answer are not asked (same rule as grilling).
2. **Clarify intent** - one question at a time: purpose, constraints, success criteria, non-goals. What need hides behind the proposed mechanism (requirements-to-spec's outcome-not-mechanism rule applies from the first minute)?
3. **Research prior art before proposing** (see *Prior-art research* below): what already exists, how others solved it, which techniques apply. Bring back links, not just summaries.
4. **Propose 2-3 genuinely different approaches** - different decompositions, not cosmetic variants (design-it-twice from codebase-design, applied pre-spec). Each with trade-offs on the dominant axis and a stated recommendation. The null option (don't build; compose or adopt an existing thing found in step 3) is always candidate #1. Each approach links the prior art it builds on.
5. **Offer a prototype when talk can't settle it.** If the riskiest assumption is about feel, UX, feasibility or performance, suggest a time-boxed throwaway prototype (a Claude artifact page for UI/interaction, a small spike script for feasibility) or point to an existing demo found in step 3. Say what question the prototype answers and that it gets thrown away.
6. **Present the design in sections scaled to complexity** - data model, interfaces, flow, risks - checking agreement per section rather than dumping a monolith.
7. **Write it down**, routed by the project's layout: `intents/I-NNN-<kebab>/intent.md` when the project has `intents/` (see project-setup; the design detail later goes into that intent's `spec.md`), `SPEC.md` §1 in a quick-tier project, otherwise `docs/specs/YYYY-MM-DD-<topic>-design.md`. Include a *Prior art* list with the links. Committed. A design that lives only in chat doesn't exist (owner-log).
8. **Self-review before handing over**: placeholders left? contradictions between sections? ambiguity a second reader would trip on? scope beyond what was agreed?
9. **User reviews the written doc** - then hand off: to grilling if the design deserves stress-testing (one-way doors present), else straight to requirements-to-spec / project-pipeline Phase 0.

## Prior-art research

Run the **source-research** skill in *light* mode. Its catalogue says where to look: products, libraries, techniques, papers, demos and public Claude artifacts. It also covers credibility tiers and safety, so don't restate them here. What brainstorming adds is the report format: a short table of *what it is · link · how it solves the problem · fit for us (reuse / borrow the idea / reject, and why) · licence if code would be reused*, with dates on anything that may change. If one source would decide the design, ask the owner before switching to deep mode (full reads).

## Divergence discipline

- Generate before judging: while collecting options, no feasibility vetoes - premature convergence is the failure mode this skill exists to prevent.
- Steal adjacently: how do neighboring domains/products solve this? (ui-design's print/physical-world borrowing, generalized.)
- Name the assumption each approach bets on; the riskiest assumption becomes milestone 1's target (project-planning).
- If the user answers "whatever you think" repeatedly, switch to decide-and-flag mode (same bail-out as grilling).

## Position in the pipeline

brainstorming (idea → design) → grilling (design → stress-tested design) → requirements-to-spec (design → tickets) → project-pipeline Phases 1+. Skipping brainstorming is fine when the input already *is* a design; skipping it because the idea "seems clear" is how confident wrong software gets built.
