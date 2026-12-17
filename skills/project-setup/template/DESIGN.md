# /project-setup: design v2

Status: **built 2026-12-17** (skills: project-setup, owner-log, skill-fit). v1 was replaced after reading the primary sources
in §8.

## 1. Goal

One command, `/project-setup`, that:
1. **interviews** the owner to understand the project (brainstorm → grill →
   domain model) before any project-specific doc is written,
2. picks a **documentation tier sized to the project's load**,
3. scaffolds that tier and the confirmed tooling (git/GitHub, CI, Docker,
   linters), and
4. leaves a memory any new session, compacted session or subagent can resume from.

It's safe to re-run: it **fills gaps only**, never overwrites, and moves a
project up a tier when the load grows.

## 2. Principles, each traced to a source

| # | Principle | Source |
|---|---|---|
| P1 | **Artifact chain with human gates**: intent.md → spec.md → plan.md → PR → metrics → next intent.md. Each stage ends by committing its artifact, and that commit opens the next gate. | Anthropic, *AI-native SDLC playbook* |
| P2 | **Small always-loaded context.** CLAUDE.md under 200 lines. Keep a line only if removing it would change what the agent does. No file maps, stack tours or framework defaults (they go stale, and the code is read fresh). | Claude Code memory docs; BMAD *Theory of Project Context* |
| P3 | **Two kinds of context, two homes.** *Implementation context* (commands, conventions, pitfalls) goes in AGENTS.md + `.claude/rules/`. *Planning context* (why, options, decisions, domain) goes in intents/, ADRs, GLOSSARY and docs/explanation. | BMAD |
| P4 | **One small state file, read first in every session.** It holds position, recent decisions, blockers and where the last session stopped. | GSD `STATE.md` |
| P5 | **Pointers need an observable trigger** ("when editing `src/billing/**`, read …"), not "when the task is complex". Agents skip optional reads. Path-scoped rules load automatically. | BMAD; Claude Code `.claude/rules` `paths:` |
| P6 | **Scale-adaptive depth**: quick / standard / full tracks. | BMAD tracks (Quick Flow / Method / Enterprise) |
| P7 | **Glossary and ADRs lazily and sparingly.** An ADR only if the decision is hard to reverse, surprising without context, *and* a real trade-off. | domain-modeling (Pocock, MIT) |
| P8 | **AGENTS.md is the single source, and CLAUDE.md is one line `@AGENTS.md`.** Claude reads AGENTS.md natively only when no CLAUDE.md/CLAUDE.local.md exists, so the import is what makes it robust. | Claude Code memory docs |

## 3. Tiers: the documentation split by project load

Chosen in the interview from these signals: expected duration, number of
features or stories, people/agents working on it, real users or production,
PII/compliance, number of bounded contexts.

### Quick: spike, script, small tool (≈ ≤ 2 weeks, solo, 1–5 changes)
```
README.md   AGENTS.md   CLAUDE.md (@AGENTS.md)   .gitignore
HANDOFF.md        state + next steps + open questions (≤ 80 lines)
SPEC.md           intent → requirements → plan → tasks in one file
GLOSSARY.md, docs/adr/   only when the first term or ADR appears (lazy)
TROUBLESHOOTING.md       only when the first entry appears (lazy; same format as §4a)
```

### Standard: real product, weeks to months (the default)
```
README.md  AGENTS.md  CLAUDE.md  HANDOFF.md  GLOSSARY.md  CONTRIBUTING.md
.editorconfig  .gitattributes  .gitignore  (LICENSE if public)
intents/
  README.md                index = the roadmap: id, title, stage, status
  I-001-<kebab>/
    intent.md              Plan: problem, outcome, affected users/systems,
                           constraints, open questions       (gate: owner accepts)
    spec.md                Design: requirements (EARS, IDs R-1…) + design,
                           units of work, flagged concerns     (gate: owner approves)
    plan.md                Build: plan-mode output, tasks → test per task,
                           requirement IDs traced              (gate: owner approves)
(no owner-log folder: owner-log is the write-back rule in §4, not a place)
docs/                      Diátaxis, for humans
  README.md                index + Templates table
  _templates/              every template: intent/{intent,spec,plan}, tutorial, how-to,
                           troubleshooting (+ index), reference, explanation, adr (+ index)
  tutorials/ how-to/ how-to/troubleshooting/ reference/ explanation/ adr/
                           created lazily, with the first real document (D10)
.claude/
  settings.json            deny .env reads, empty attribution, project hooks
  rules/                   path-scoped rules (P5)
  hooks/session-start.sh   re-injects HANDOFF's "Now" block (start/resume/compact)
  skills/  agents/         (.gitkeep)
.github/workflows/ci.yml   + PULL_REQUEST_TEMPLATE.md (links intent/spec/plan)
```

### Full: team, production, compliance, several contexts
Standard, plus:
```
GLOSSARY-MAP.md + <context>/GLOSSARY.md + <context>/docs/adr/
SECURITY.md   docs/explanation/threat-model.md   docs/explanation/architecture.md
docs/how-to/runbooks/   docs/reference/test-strategy.md   docs/reference/nfr.md
.github/CODEOWNERS   CI: plan.md ↔ diff check, evals, security scan (semgrep)
Maintain loop: a metric alert or incident writes the next intent.md
```

**Moving up a tier:** re-running with `--tier standard` fills the gaps.
Quick's `SPEC.md` becomes `intents/I-001-*/` (intent/spec/plan split), and
HANDOFF's open items move into the intent they belong to. The script reports the move first and
asks before doing it.

## 4. Memory that survives lost-in-the-middle

### Owner-log = the write-back rule (a behaviour, not a folder)

Whatever the chat concludes is written, **in the same turn**, into the one
document where that kind of fact lives. There's no transcript, no diary and no
second copy. Each fact has exactly one home, and other places link to it.

| What the chat produced | Its one home |
|---|---|
| Architectural decision that meets the P7 bar | new `docs/adr/NNNN-*.md` (a changed one: new ADR, the old one superseded) |
| Decision inside a feature (scope, behaviour, approach) | the intent's `spec.md` (requirements/design) or `plan.md` (how/tasks) |
| Change to what we build or why | the intent's `intent.md`, or a new intent |
| New or sharpened domain term | `GLOSSARY.md` |
| Fact about how the system works now (API, config, commands, schema) | `docs/reference/*` |
| Why something is designed this way (below ADR bar) | `docs/explanation/*` |
| A procedure the owner or an agent will repeat | `docs/how-to/*` |
| Rule that changes how agents work (convention, pitfall, owner preference about the work) | `AGENTS.md`, or `.claude/rules/<scope>.md` if it applies to certain paths only |
| Open question | the intent's `## Open questions`; a cross-cutting one goes in HANDOFF "Open" |
| Next action | a task in the intent's `plan.md`; without an intent, HANDOFF "Next" |
| A problem whose cause was non-obvious, took more than one attempt, or will recur | `docs/how-to/troubleshooting/<area>.md` entry (§4a) |
| What shipped | one line in `CHANGELOG.md`, tagged by domain, linking the intent or ADR |
| Idea, not scheduled | `intents/README.md` → "Parked" list |
| Where we stand right now | `HANDOFF.md` (rewritten) |

Never: transcripts, chat narration, the same fact in two places, or secrets.

### 4a. Troubleshooting: a record of evidence, not a recipe

From Amazoff (`docs/how-to/troubleshooting/<area>.md`, entries run symptom →
cause → fix → why it recurs → prevention), extended so a future session
**evaluates** a recorded fix instead of applying it blindly:

```
## <symptom as the user or log sees it>
Status: active | superseded by <link> | obsolete (<why>)
Verified: <date> · <commit> · <versions that matter, e.g. Laravel 12.3, PHP 8.4>
Symptom.   what is seen, including the misleading part
Confirm.   a command or check that proves THIS cause (not just this symptom)
Cause.     the mechanism
Fix.       what was changed (commit link); workaround or root-cause fix?
Applies when / doesn't apply when.   versions, environment, config
Why it recurs.   and the prevention (test, hook, CI check, rule)
Rejected.  fixes tried that didn't work, and why
```

The rule (in AGENTS.md, triggered by any error or failing check):
1. Search troubleshooting by symptom first. A match is a **hypothesis**, not an answer.
2. Run its **Confirm** check and compare **Applies when** with today's versions.
   If either fails, investigate fresh; the entry may be stale or a lookalike.
3. Be critical: if the recorded fix is a workaround (pin, retry, sleep,
   suppression), say so and consider whether the root cause is now fixable.
4. Afterwards, update the entry: refresh **Verified**, or mark it
   superseded/obsolete and add the new one. Never leave a wrong entry active.

Entry bar: misleading symptom, non-obvious cause, or likely to recur. Typos
and one-off slips don't qualify.

### Supporting it

- **Read order** (in AGENTS.md, with triggers): `HANDOFF.md` always → the active
  intent's `plan.md` when building → `docs/how-to/troubleshooting/` on any error or failing check → GLOSSARY when naming things → an ADR when
  changing what it covers → `docs/reference/*` when touching that area.
- **HANDOFF.md** (GSD STATE role, ≤ 60 lines, rewritten, never appended):
  Now (active intent / stage / next step) · Recently changed (≤ 5 links to the
  docs edited) · Open · Stopped at.
- **Re-injection**: the project SessionStart hook prints HANDOFF's "Now" block,
  including after `/compact`, so the current state sits at the *end* of context.
- **Enforcement**: the routing table is a short section of AGENTS.md (always
  loaded). A global `owner-log` skill holds the detailed version with examples.
  At session end, HANDOFF is rewritten, and the commit carries the doc edits
  together with the code they explain.

### 4b. Ownership and parallel work (owner, 2026-12-17)
- One agent owns an intent **end to end**: logic, UI, tests, and the CI/deploy it
  needs. That's the most token-efficient option: one spec + plan + the touched code
  per context, no interface contracts between layers, no cold-start handoffs.
- Parallel work runs **across intents** (one branch or worktree each), never across
  layers of one intent. `plan.md` lists **Touches** (paths), so overlapping plans
  are visible before work starts.
- Too big for one session → **units of work**, each an end-to-end slice. Never split by layer.
- Domains are **tags** (`domains:` front-matter), not folders. Cross-cutting
  infrastructure/CI is its own intent. Docs split by business area only in the
  full tier (GLOSSARY-MAP).

### 4c. Standard templates (owner, 2026-12-17)
One convention (D10, 2026-12-17): every template lives in `docs/_templates/`
(intents in `docs/_templates/intent/`), and a Diátaxis folder is created only
when its first real document is written, with its index copied from
`_templates/` - so a new repo has no empty folders. Each template opens with a
comment that says what belongs in the document and routes everything else elsewhere
(Diátaxis: tutorial = learning, how-to = a goal, reference = present facts,
explanation = why). Docs that describe the present carry `Last verified: date ·
commit`. Also: ADR, troubleshooting, runbook (full), PR, bug/feature issue
templates (a feature request maps onto intent.md fields), CHANGELOG line
format, GLOSSARY format (domain-modeling). The `.claude/rules` template lives in
`template/snippets/` because a `_template.md` inside `.claude/rules/` would load
in every session.

## 5. The command flow

1. **Detect**: empty folder vs existing project. Stack from manifests. Existing
   docs layout. Current tier, if any.
2. **Interview** (allowed to grill; the owner can say "enough" at any point):
   - **brainstorming** if the idea is still fuzzy → a concrete idea
   - **grilling** with a recommended answer per question: scope, users,
     success, constraints, and the tier signals in §3
   - **domain-modeling** (via grill-with-docs) → GLOSSARY terms + first ADRs
   - Close: restate the project in ≤ 10 bullets plus the proposed tier, and get a yes.
3. **Skeleton** for the tier (deterministic script, fill-gaps, `.gitkeep` in
   empty folders) → report: created / present / differs.
4. **Specific docs from the interview**, routed by the §4 table: AGENTS.md
   (behaviour rules only), intents/I-001 `intent.md` (or SPEC.md in quick),
   GLOSSARY, ADRs, HANDOFF.md.
5. **Tooling, one question round**: git init · GitHub repo (name, public or
   private) · the stack's proposed CI checks (PHP: Pint/PHPStan/Pest; Node:
   eslint/tsc/vitest; Python: ruff/pytest; .NET: build/test; Gradle:
   build/test) · Docker + compose · semgrep · dependabot.
6. **GitHub**, only after the explicit yes: `gh repo create`, first commit (no
   AI attribution), push.
7. **skill-fit**: the phase comes from the intent's stage (intent/spec → plan,
   plan.md approved → build, …).

## 6. Where things live (all owner-neutral; this goes to GitHub)

- `~/.claude/skills/project-setup/`: SKILL.md (the flow) + `scaffold.py`
- `~/.claude/skills/project-setup/template/{base,quick,standard,full}/`: dot-files are stored as
  `dot-*` (e.g. `dot-gitignore`, `dot-claude/`) so they don't act inside the
  claude-config repo; the script renames them when it copies.
- CI, Docker and `.gitignore` are written per project at setup time (GitHub's
  gitignore templates via `gh api`; CI/Docker by Claude from the confirmed list),
  not kept as stack templates that would go stale.
- Installed today: `grill-with-docs` + `domain-modeling` (Pocock, MIT, unmodified)

## 7. Open points for the owner

1. **Resolved (owner, 2026-12-17):** owner-log is the write-back rule (§4),
   with no decisions.md. Consequence: the global `grilling` skill stops writing
   `plan/decisions.md` and routes each landed decision through the §4 table.
   spotify-theme-studio keeps its diary-style owner-log until it's migrated
   (only if asked).
2. **Resolved:** intent files use Anthropic's names: `intent.md` / `spec.md` / `plan.md`.
3. **Resolved:** the default tier when the interview is skipped is **standard**.
4. **Resolved:** a root `CHANGELOG.md` (Keep a Changelog), one line per entry,
   tagged by domain, linking the intent or ADR. Older versions are archived to
   `docs/changelog/vX.Y.md` at each release.
6. **Resolved:** troubleshooting folder per §4a (owner, 2026-12-17).

5. **Resolved:** public repos get MIT by default.

## 8. Sources read (2026-12-17)

- Anthropic, *The AI-native SDLC playbook* (L. Claxton): PDF saved in
  `~/Downloads/anthropic-ai-native-sdlc-playbook/`
- Claude Code docs: *How Claude remembers your project* (memory), *Best practices*
- BMAD-METHOD: *The Theory of Project Context*; tracks (Quick Flow / Method / Enterprise)
- GSD Core (`open-gsd/gsd-core`, MIT; `gsd-build/get-shit-done` is archived): `templates/state.md`
- AWS AI-DLC (`awslabs/aidlc-workflows`): Inception → Construction → Operations
- Pocock skills (MIT): grill-with-docs, domain-modeling, ADR/GLOSSARY formats
