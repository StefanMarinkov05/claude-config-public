---
name: security-testing
description: "Owns attacking your own web app to find security bugs: the reasoning-layer code read (authorisation, IDOR, trust boundaries, business logic, resource exhaustion), input-abuse probes, DAST scanners and dependency audits, testing a live system safely, and the security finding format with expected-behaviour contracts. Use when probing, pentesting, scanning or auditing an app you are authorised to test, confirming a suspected vulnerability, or writing up a security finding. Not for the preventive rules while writing code (security-baseline), the overall test strategy and layer order (website-testing) or the PR review pass (code-review)."
---

# Security testing

Prevention is security-baseline; this skill is the other half: proving, from the attacker's side, that the rules hold. The expensive bugs (authorisation, IDOR, business logic) are inference chains that no scanner can see, so the order of work is **read, then probe, then scan**, never scan alone.

## Before anything: scope

- Your own development environment: test freely.
- Anything shared, staging or live: only with **written authorisation** (hosts, techniques, window, a named contact). Rules and risk tiers: `references/live-system.md`.
- Installing a scanner or audit tool: check and report its licence first (the owner's rule), and prefer what the stack already ships (`composer audit`, `npm audit`).

## Order of work

0. **Name the invariants** you are attacking (website-testing `references/thinking-in-invariants.md`). A pass without targets is a click-around.
1. **Read the code** - `references/code-read.md`: routes and binding, client-writable identifiers (check-at-mount / use-later), query scoping, policies and the super-admin trap, injection beyond SQL, sessions, uploads, trust boundaries, **resource exhaustion** through allowed actions. This step finds the bugs that matter.
2. **Probe what the read suspected** - `references/input-abuse.md`: the value playbook for every client-controlled input and route parameter, attribute breakout, and the second class of failure (a silently wrong answer, not a crash). It is per-property: one fixed field says nothing about its neighbour.
3. **Confirm** a finding with a rolled-back transaction or a throwaway account, never against real data.
4. **Scan** - `references/scanners.md`: passive baseline first, full active scans only against your own dev; authenticated scans have silent traps; **prove the scan reached the app** from the server log before believing a clean result; dependency audits.
5. **Live system**, only when the question can't be answered anywhere else and only with the authorisation above - `references/live-system.md`: tiers 0-4, stop at the lowest that answers; no rollback in production, so tagged test data and a known cleanup path.
6. **Write it up** - `references/finding-format.md`: a technical record for the team and a separate, thinner assurance summary for outsiders; each finding states its **expected-behaviour contract** (404 / 403 / silent no-op / generic rejection / logged exception / rollback) so a later change is a visible regression. Dismissed suspicions are recorded too ("examined and dismissed").

## Rules that apply everywhere

- **Blockers**: injection, authorisation bypass, secret exposure, broken session. Everything else is ranked by what an attacker gains.
- **A clean scan is not evidence** until coverage is proven; a scanner that never authenticated has tested the login page.
- **Reveal the least information consistent with the legitimate case**: not-yours and nonexistent look the same.
- **Where results go** (owner-log): findings per `finding-format.md`; an accepted risk goes to the threat model, not into an ADR; a non-obvious tooling problem goes to troubleshooting.
- The references' examples come from one Laravel/Livewire/MySQL shop. The reasoning carries to any stack; translate the framework names (typed route binding, `#[Locked]`, `Gate::before`) to the stack you are testing.
