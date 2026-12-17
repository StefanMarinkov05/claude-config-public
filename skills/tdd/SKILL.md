---
name: tdd
description: "Owns the test-first process: the red-green-refactor loop, pre-agreed test seams, where tests live, and test anti-patterns (tautological, implementation-coupled, horizontal slicing). Use when building features or fixing bugs test-first, on \"TDD\" or \"red-green\", when deciding where tests go, or judging whether existing tests are worth keeping. Not for which layers a web app tests (website-testing), race tests (concurrency), or completion evidence (verification-gates)."
---

# Test-Driven Development

The red → green loop, disciplined so it produces tests worth keeping. Complements code-quality (what to test - invariants, layers) with *how* to drive implementation from tests and *where* tests may live.

## Pre-agreed seams (the rule that tames agents)

A test lives at a **seam** - the public interface where behavior is observable without reaching inside (see codebase-design). **Before writing any test, name the seams under test and confirm them** - with the user, or in the task ticket for agent work (the planner pre-agrees seams at Phase 3, implementers may not invent new ones silently).

Why this rule carries so much weight: you can't test everything, so seam agreement is how testing effort lands on critical paths instead of sprawling over every internal function - and for agents specifically, it's the fence that prevents the classic failure of 400 lines of tests coupled to implementation details nobody wanted. A test at an unconfirmed seam is scope creep (verification-gates G2).

## The loop

1. **Red first**: write one failing test at an agreed seam. Watch it fail - a test never seen red proves nothing (it may pass vacuously).
2. **Green minimally**: only enough code to pass. No speculative features, no anticipating future tests.
3. **Repeat in vertical slices**: one test → one implementation → next test, each informed by what the last cycle taught.
4. **Refactoring is a separate stage** - after green, with the suite as the net; never mixed into the red-green cycle (and per git-workflow, a separate commit).

**Never horizontal-slice** (all tests first, then all implementation): bulk-written tests verify *imagined* behavior and shape, go insensitive to real changes, and commit you to structure before understanding exists. This is the tracer-bullet principle from project-planning applied at test scale.

## Anti-patterns (reject in review - these are G3 findings)

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (queries the DB directly instead of using the interface). The tell: refactoring breaks it though behavior didn't change. Fix: test at the seam; replace adapters (in-memory fake) rather than layering mocks.
- **Tautological**: the assertion recomputes the expected value the same way the code does - `expect(add(a,b)).toBe(a+b)`, a hand-derived snapshot, a constant compared to itself. It passes by construction and can never disagree with the code. Expected values must come from an **independent source of truth**: a known-good literal, a worked example, the spec. This is the single most common agent-written-test defect - check for it explicitly.
- **Vacuous green**: a test that was never observed red (asserts nothing meaningful, or the setup dodges the code path). Mental mutation test: flip an operator in the code - would this test notice?
- **Green for the wrong reason**: passes, but a *different* mechanism produced the result (a nested check fired first; a sibling guard or a database constraint subsumes the one under test). For security and concurrency tests the mental mutation is not enough: **delete the mechanism, watch it go red, restore it**; deny by exactly one permission, never by zero; assert the message, not only the error class. The four ways a deletion test stays green anyway, with examples: website-testing `references/test-quality.md` (the owner of test-quality theory).
- **Test-as-mirror**: one test file per source file, one test per method, regardless of behavior. Tests mirror the *contract*, not the file tree.

## TDD for bug fixes

The minimized repro (debugging-protocol) becomes the red test at the correct seam *before* the fix - then red → fix → green → **revert the fix → red → restore → green** → full suite. The revert step is the "delete the mechanism" check applied to every bug fix: it proves the fix, not something else, made the test pass (procedure and evidence: debugging-protocol Phase 5). If no seam exists where the real bug pattern can be exercised (the bug needs a caller-chain a unit test can't replicate), **that absence is itself a finding**: document it and route an architecture task (codebase-design) rather than writing a false-confidence test at the wrong seam.

## When not to TDD

Exploratory prototypes (throwaway declared - project-pipeline prototype mode), UI pixel-pushing, and spikes answering "is this even possible". Write those without tests, then *rebuild* the keeper test-first - don't retrofit tests onto the spike and promote it.
