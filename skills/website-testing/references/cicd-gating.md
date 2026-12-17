# CI/CD gating

Making the checks run automatically, and knowing exactly what a green tick
does and does not mean.

## What belongs in the pipeline

In cost order, cheapest first, so a failure returns the fastest signal:

1. **Formatter check** — seconds. Mechanical to fix.
2. **Type analyser** — under a minute.
3. **Unit + integration + system tests** — minutes; shard if needed.
4. **Dependency audit** — seconds. Advisory rather than blocking, unless a
   policy says otherwise.
5. **Concurrency tests** — slow, and must not run in parallel with themselves.
6. **DAST baseline scan** — about a minute; worth running per deploy rather
   than per push.

Full active scans, stress seeding, and browser-driven passes do **not** belong
on every push. They are periodic or on-demand.

## The trap that makes a green tick meaningless

**If CI discovers tests from a hand-maintained file list, a new test file runs
nowhere until it is added.** It does not error. The suite passes. The new test
simply does not exist as far as CI is concerned — which is worse than a failing
test, because it looks like coverage.

**Rule: a new test file is added to a shard in the same change that creates
it.** If the project has a placement rule (by default this shard, by exception
that one), follow it rather than hand-tuning a balance; let a shard that
visibly drifts be re-measured later.

The general form: **whatever mechanism CI uses to find tests, verify a newly
added file is actually picked up.** Add a deliberately failing test, push, and
confirm CI goes red. That is the deletion method applied to the pipeline
itself.

## Sharding

Split by runtime, not by directory tidiness. Two things dominate:

- **Tests with expensive per-test setup** (full reseed, permission cache
  rebuild) belong together and dominate whatever shard holds them.
- **Concurrency tests must not run under parallel test execution** — they need
  real separate connections and a wall-clock barrier; parallel workers with
  per-worker databases break both assumptions.

Re-measure occasionally. A shard split that was balanced six months ago is not.

## CI environment parity

The most common CI-only failure is an environment difference, not a code
difference:

- **Database.** CI must run the same engine and version as development.
  Constraint behaviour, ordering without `ORDER BY`, and collation all differ.
- **Time zone and locale.** A date assertion passing locally and failing in CI
  is almost always this.
- **Memory limits.** A type analyser's workers can exhaust a default limit and
  report the crash in the same shape as a real finding.
- **Environment variables.** A child process reads the environment file, not
  the test configuration — so a spawned worker can silently run against the
  wrong database.
- **Third-party credentials.** External APIs should be faked in CI. A pipeline
  needing real credentials will be disabled the first time they expire.

## What a green tick does not mean

Worth stating explicitly in the project's own documentation, because people
read a tick as "safe to merge":

- It does not mean the behaviour is right — only that the assertions written so
  far hold (`test-quality.md`).
- It does not mean the new code is covered, if the discovery mechanism missed
  it.
- It does not mean it is secure — no scanner in the pipeline finds
  authorization bugs (security-testing `code-read.md`).
- It does not mean it is fast — unless a performance gate exists
  (`performance-testing.md`).

**And if a green check does not block merging, say so.** A pipeline that is
advisory rather than blocking is a legitimate choice, but an undocumented one
leads people to assume enforcement that isn't there.

## Pre-merge discipline

Before opening or updating a pull request:

1. **Merge the target branch in and resolve conflicts as part of that same
   session** — do not leave a conflict for the PR to surface later.
2. **Re-run the full local gate afterwards.** A textually clean merge can
   combine two branches into behaviour neither had alone, and that is precisely
   what neither branch's tests cover.

## Deploy, rollback, observability, readiness

Owned by the **devops-cicd** skill (build once and promote, environment parity, append-only migrations and expand/contract, one-command rehearsed rollback, deployment strategy, observability, the readiness checklist). This file keeps only what is specific to CI as a test gate.

## Checklist

- [ ] Cheapest checks first
- [ ] New test files registered wherever CI discovers tests — verified by making one fail
- [ ] Concurrency tests excluded from parallel execution
- [ ] CI database engine and version match development
- [ ] External APIs faked; no real credentials required
- [ ] Whether a green tick blocks merge is documented
- [ ] Target branch merged and full gate re-run before opening a PR
- [ ] Integrations that have only ever run against a fake recorded as unproven
