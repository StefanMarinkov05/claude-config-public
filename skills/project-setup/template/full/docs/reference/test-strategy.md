# Test strategy

<!-- What is tested where, and what blocks a merge. Update it when a level or gate changes. -->

Last verified: <YYYY-MM-DD>

| Level | Covers | Tooling | Runs | Blocks merge? |
|---|---|---|---|---|
| Unit | | | every PR | yes |
| Integration | | | every PR | yes |
| End-to-end | critical user journeys: <list> | | every PR / nightly | |
| Non-functional | NFR-IDs: <list> | | nightly | |
| Evals (AI behaviour) | | | every PR touching prompts | |

## Targets
<!-- Coverage / mutation thresholds and why those numbers. -->

## Test data
<!-- Factories, seeds, anonymised fixtures; never production PII. -->

## Flaky tests
<!-- Policy: quarantine label, owner, fix-by date; a flaky test is a bug. -->
