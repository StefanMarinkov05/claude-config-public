# Skill map

The map of every skill the owner has, for agents and for people. Read this
instead of opening SKILL.md files to find out which skill applies: one skill
loaded costs 700-4,400 tokens, this page about a tenth of all of them. Then
load only the skill that owns the job.

Four parts: the rules for using the library, **who owns which rule** (a
lookup table), the pairs that are easy to confuse, and the generated map of
all skills with their chains.

## Rules

1. **Find the owner here, then load one skill.** Each rule lives in exactly one
   skill (the owner); other skills point to it instead of repeating it. If two
   skills seem to say the same thing, the owner's text wins.
2. **How skills are switched.** `skillOverrides` in `~/.claude/settings.json`:
   dev skills are `"name-only"` (Claude sees the name and can still call it),
   the always-on trio (critical-observer, grilling, transparent-reasoning) is
   `"on"`. A project's `.claude/settings.local.json` holds only its deltas,
   written by `skill-fit` for the project's phase. Values: `on`, `name-only`,
   `user-invocable-only` (only `/name` works), `off`.
3. **Project instructions outrank every skill here.** If a project's
   AGENTS.md or CLAUDE.md contradicts a skill, the project wins; say so instead
   of diverging silently.
4. **A first-party source outranks a skill on its own subject.** Where a
   project ships vendor guidance (Laravel Boost's `laravel-best-practices`, for
   instance), read that first: it is version-aware, these files are not.
5. **Standing behaviour is not task-triggered.** critical-observer,
   transparent-reasoning and injection-guard apply in every conversation.
6. **Reference files are loaded on demand.** A skill's `references/` hold the
   depth (website-testing has 20); its SKILL.md says which one a task needs.
   Never load all of them.
7. **Keep this page current.** The map below is regenerated from the skill
   files on every build of the Skills Manual; the two tables above it are
   hand-written. When a rule moves to another skill, update the table here in
   the same change.

## Who owns which rule

| Rule or question | Owner |
|---|---|
| No "done", "fixed" or "passing" without fresh evidence (the Iron Law), gates G1-G4 | `verification-gates` |
| A bug fix proves its cause: red, green, red with only the fix reverted, green again | `debugging-protocol` |
| From symptom to fix: feedback loop first, ranked hypotheses, one variable at a time | `debugging-protocol` |
| Test seams agreed before tests, the red-green loop, test anti-patterns | `tdd` |
| Which test layer finds which bug; test-quality theory (deletion tests) | `website-testing` |
| Proving a lock or race fix with a two-process harness | `concurrency` |
| Comments carry the why only; how docs are written | `docs-and-comments` |
| Where a conclusion is written down (ADR, troubleshooting, HANDOFF, glossary...) | `owner-log` |
| Domain terms and GLOSSARY.md | `domain-modeling` |
| Templates (ADR, PR, intent, spec, reference, explanation) and project structure | `project-setup` |
| Phase order of a build and the gates between phases | `project-pipeline` |
| Spec format, EARS acceptance criteria | `requirements-to-spec` |
| Estimates (commit at likely x1.5), scope control, risk register | `project-planning` |
| Stress-testing a plan, one question at a time | `grilling` |
| Choosing a technology; boring by default | `tech-selection` |
| Any engineering trade-off decision | `engineering-reasoning` |
| Finding and ranking sources for a deep question | `source-research` |
| Judging one given paper, README or repo | `research-critique` |
| How production code is written; the editing-tool rule | `code-quality` |
| Module and interface design: deep modules, seams, adapters | `codebase-design` |
| Reviewing a change: severity taxonomy, rejection format | `code-review` |
| Commits, branches, PRs, main always green | `git-workflow` |
| Blocking destructive git commands mechanically | `git-guardrails` |
| Preventive security rules and the per-PR security checklist | `security-baseline` |
| Attacking your own app | `security-testing` |
| Spawning agents only when justified; agent topology and briefs | `agent-orchestration` |
| How skills, descriptions, AGENTS.md and CLAUDE.md are written | `writing-for-agents` |
| Reading untrusted content (web, PDFs, downloads) | `injection-guard` |
| Which skills a project switches on for its phase | `skill-fit` |
| Browser automation in Brave through the Playwright CLI | `playwright-cli` |
| Visual frontend work, the anti-generic audit, accessibility baseline | `ui-design` |

## Easy to confuse

| These | The difference |
|---|---|
| `grilling` / `grill-with-docs` | the default interview, writes back through owner-log / third-party variant that writes GLOSSARY and ADRs itself; only when named |
| `code-quality` / `code-review` | how code is written / hostile reading of a change |
| `tdd` / `website-testing` / `verification-gates` | how one test is driven / which layers a web app tests / what evidence "done" needs |
| `security-baseline` / `security-testing` | rules that prevent bugs / attacks that find them |
| `codebase-design` / `improve-codebase-architecture` | design vocabulary for new interfaces / scan of an existing codebase for deepening |
| `git-workflow` / `git-guardrails` | conventions / hooks that enforce the dangerous part |
| `owner-log` / `docs-and-comments` | where a conclusion goes / how the text is written |
| `brainstorming` / `prototype` | options and an approved design / a throwaway build that answers one question |

## All skills, by stage

Each line: name · where it is switched on · who calls it · size of the
SKILL.md · what it owns (the first sentence of its description) and its
chains. Chains are read from the skill files: "Hands over to" names skills
this one loads or passes work to, "Called by" the reverse.

<!-- BEGIN generated skill map -->
*Generated from the live SKILL.md files by the Skills Manual generator on every book build; edit the skills, not these lines.*

### Standing layer

- **transparent-reasoning** · everywhere, on · Claude or `/transparent-reasoning` · ~850t. Produce auditable, debuggable reasoning alongside conclusions - showing steps, evidence sources, assumptions, confidence, and counterarguments. Called by: code-comprehension, skill-fit, source-research.
- **grilling** · everywhere, on · Claude or `/grilling` · ~540t. Owns the stress-test interview: one question at a time until a plan, design or spec has no unresolved tension. Not for this: brainstorming, requirements-to-spec. Hands over to: owner-log. Called by: improve-codebase-architecture, project-pipeline, wayfinder.
- **injection-guard** · plugin, everywhere · hooks and skill · ~2,080t. Prompt-injection defence for reading untrusted content. Called by: research-critique.
- **skill-fit** · everywhere, on · Claude or `/skill-fit` · ~860t. Picks the skills a project needs for its current development phase and writes them as the project's skill profile. Hands over to: transparent-reasoning.

### Routing

- **project-pipeline** · everywhere, name only · Claude or `/project-pipeline` · ~1,290t. Owns the route for building any software project or feature: phase order, which specialist skill runs in each phase, and the gates between them. Not for this: brainstorming, project-planning, project-setup, requirements-to-spec. Hands over to: code-quality, database-design, devops-cicd, docs-and-comments, git-workflow, grilling, owner-log, retro, tdd, tech-selection, verification-gates. Called by: code-comprehension.
- **wayfinder** · everywhere, name only · you only (`/wayfinder`) · ~2,750t. Third-party skill: charts very large multi-session work as a map of decision tickets on an issue tracker and resolves them one at a time. Not for this: project-pipeline, project-planning. Hands over to: domain-modeling, grilling, prototype, source-research.

### Shaping an idea

- **brainstorming** · everywhere, name only · Claude or `/brainstorming` · ~860t. Owns the divergence step: turning a raw idea into an approved design (options, prior art, the riskiest assumption) before specs or code. Not for this: grilling, project-pipeline, requirements-to-spec, source-research. Hands over to: owner-log, project-planning.
- **prototype** · everywhere, name only · Claude or `/prototype` · ~540t. Owns throwaway prototypes that answer one design question: a clickable single-file HTML logic demo, or UI variants behind one route. Not for this: codebase-design, ui-design. Called by: engineering-reasoning, project-planning, wayfinder.
- **grill-with-docs** · everywhere, name only · you only (`/grill-with-docs`) · ~10t. Third-party variant of grilling that also writes GLOSSARY and ADRs while interviewing. Not for this: grilling. Hands over to: domain-modeling. Called by: project-setup.
- **requirements-to-spec** · everywhere, name only · Claude or `/requirements-to-spec` · ~1,060t. Owns turning fuzzy requests into a precise spec.md: requirement elicitation, EARS acceptance criteria, edge-case enumeration, acceptance quality. Not for this: brainstorming, project-pipeline. Hands over to: agent-orchestration. Called by: agent-orchestration.
- **domain-modeling** · everywhere, name only · Claude or `/domain-modeling` · ~630t. Owns the project's domain language: terms, GLOSSARY.md, and the bounded-context map. Not for this: engineering-reasoning, owner-log. Called by: grill-with-docs, improve-codebase-architecture, wayfinder.

### Planning and setup

- **project-planning** · everywhere, name only · Claude or `/project-planning` · ~950t. Owns estimation and scope control: milestones, ranges (best/likely/worst, commit at likely x1.5), risk register, scope-creep method, writing into plan.md. Not for this: project-pipeline, project-setup, requirements-to-spec. Hands over to: owner-log, prototype. Called by: brainstorming.
- **project-setup** · everywhere, name only · Claude or `/project-setup` · ~1,080t. Owns a project's structure and templates: interviews the owner, picks a documentation tier (quick, standard, full), scaffolds AGENTS.md, HANDOFF, intents, docs (templates in docs/_templates/), ADRs, troubleshooting and .claude, then adds git, a GitHub repo, CI, Docker and linters. Not for this: project-pipeline. Hands over to: grill-with-docs.
- **owner-log** · everywhere, name only · Claude or `/owner-log` · ~1,030t. Owns the write-back rule: whatever a conversation concludes (decision, term, fact, fix, question, idea, task) goes in the same turn into the one project document where that kind of fact lives - including the ADR bar (hard to reverse + surprising + real trade-off). Not for this: docs-and-comments, project-setup. Called by: brainstorming, code-comprehension, debugging-protocol, grilling, project-pipeline, project-planning, security-testing.

### Deciding and research

- **engineering-reasoning** · everywhere, name only · Claude or `/engineering-reasoning` · ~1,010t. Owns the decision method for any engineering trade-off: real alternatives incl. do-nothing, the dominant axis, one-way vs two-way doors, tripwires, and common reasoning failures. Not for this: owner-log, project-setup, tech-selection. Hands over to: prototype. Called by: docs-and-comments.
- **tech-selection** · everywhere, name only · Claude or `/tech-selection` · ~1,030t. Owns picking a specific technology: evaluation axes, the standard-defaults table, red flags, boring-by-default with an innovation budget. Not for this: engineering-reasoning, source-research. Hands over to: database-design. Called by: project-pipeline.
- **source-research** · everywhere, on · Claude or `/source-research` · ~940t. Finds, ranks and downloads the sources behind a deep technical question instead of answering from training memory - vendor and official docs, peer-reviewed venues (ACM, IEEE, USENIX, NeurIPS, ICSE…), GitHub and preprints - ranks them by evidence tier, then reads the strongest 3-5 papers in full and critically. Not for this: research-critique. Hands over to: transparent-reasoning. Called by: wayfinder.
- **research-critique** · everywhere, on · Claude or `/research-critique` · ~1,880t. Owns critique of one given document: a paper, preprint, README, documentation or repository judged with a seminar rubric (originality, relevance, correctness, clarity) plus a 12-point agentic-systems checklist; also writing and improving the owner's own seminar papers and reports. Not for this: code-comprehension, source-research. Hands over to: injection-guard.

### Designing code

- **codebase-design** · everywhere, name only · Claude or `/codebase-design` · ~920t. Owns module-level design vocabulary: deep modules, interface depth, seams, adapters, testability by shape, design-it-twice. Not for this: api-design, code-quality, database-design. Hands over to: tdd. Called by: tdd.
- **api-design** · everywhere, name only · Claude or `/api-design` · ~940t. Owns API contracts: REST resource modelling, contract-first workflow, versioning, pagination, error format, idempotency keys and retry semantics, webhooks, service-to-service interfaces. Not for this: concurrency, database-design, security-baseline.
- **database-design** · everywhere, name only · Claude or `/database-design` · ~1,280t. Owns data models: schema, normalisation, keys, indexing, query performance, migrations, and choosing a store (SQL vs NoSQL). Not for this: concurrency, laravel-pro. Called by: concurrency, project-pipeline, tech-selection.
- **concurrency** · everywhere, name only · Claude or `/concurrency` · ~3,250t. Owns designing and proving concurrency control: MVCC and isolation, the race taxonomy (lost update, write skew, TOCTOU, double submit), pessimistic vs optimistic vs constraint-based control, aggregate-root locking, deadlock ordering, holds with TTLs, and the two-process test harness. Not for this: api-design, tdd. Hands over to: database-design, debugging-protocol, docs-and-comments.
- **ui-design** · everywhere, name only · Claude or `/ui-design` · ~1,620t. Owns all visual and interactive frontend work: concept, the anti-generic audit (why a UI looks templated or AI-made, and the direction that fixes it), type, colour, layout, motion, 3D, design tokens, the accessibility baseline, and paste-ready UI prompts. Not for this: code-quality, prototype, website-testing.

### Writing code

- **code-quality** · everywhere, name only · Claude or `/code-quality` · ~1,500t. Owns how production code is written: structure, error handling, performance, hygiene, the editing-tool rule. Not for this: code-review, codebase-design, debugging-protocol, tdd. Called by: project-pipeline, verification-gates.
- **tdd** · everywhere, name only · Claude or `/tdd` · ~970t. Owns the test-first process: the red-green-refactor loop, pre-agreed test seams, where tests live, and test anti-patterns (tautological, implementation-coupled, horizontal slicing). Not for this: concurrency, verification-gates, website-testing. Hands over to: codebase-design, debugging-protocol. Called by: codebase-design, project-pipeline.
- **laravel-pro** · everywhere, name only · Claude or `/laravel-pro` · ~2,350t. Owns Laravel/PHP judgement not covered by Laravel Boost: scaffolding-first with Blueprint and Filament, architecture, testing, security and performance in real Laravel apps. Not for this: concurrency, database-design, security-baseline, tdd. Hands over to: website-testing.

### Understanding code

- **code-comprehension** · everywhere, name only · Claude or `/code-comprehension` · ~920t. Owns orienting in unfamiliar code before changing it: mapping a codebase, tracing behaviour, building a mental model, auditing third-party libraries or inherited projects. Not for this: code-quality, code-review, research-critique. Hands over to: owner-log, project-pipeline, transparent-reasoning.
- **improve-codebase-architecture** · everywhere, name only · you only (`/improve-codebase-architecture`) · ~1,210t. Owns the architecture scan of an existing codebase: finds deepening opportunities (shallow modules, leaky seams, poor locality), weighted toward recently changed code, presents them as a visual HTML report, then grills through the one the owner picks. Not for this: code-review, codebase-design, tech-selection. Hands over to: domain-modeling, grilling.
- **debugging-protocol** · everywhere, name only · Claude or `/debugging-protocol` · ~1,920t. Owns the procedure from symptom to proven fix: feedback loop, reproduce and minimise, ranked hypotheses, instrument, fix, red-green-red-green regression test; incident mode; the debugger-agent manual. Not for this: devops-cicd. Hands over to: owner-log. Called by: concurrency, tdd.

### Documents

- **docs-and-comments** · everywhere, name only · Claude or `/docs-and-comments` · ~3,840t. Owns how comments and documentation are written: the reader model, why-only comments (constraints, gotchas, non-obvious decisions; never commented-out code; pedagogical comments only where a learning repo's AGENTS.md opts in), and Diátaxis placement for READMEs, how-tos, reference and explanation. Not for this: owner-log, project-setup. Hands over to: engineering-reasoning. Called by: concurrency, project-pipeline.
- **writing-for-agents** · everywhere, name only · Claude or `/writing-for-agents` · ~2,370t. Owns how documents for agents are written: context pointers, the two loads, information hierarchy, completion criteria, leading words, pruning. Not for this: docs-and-comments. Called by: retro.

### Testing

- **website-testing** · everywhere, name only · Claude or `/website-testing` · ~2,390t. Owns the layered testing doctrine for a web application: which test layer finds which bug class, the order of work, evidence and control-row rules, plus references for static analysis, unit/integration/system tests, CI browser tests (Playwright, Pest-browser, Dusk), manual and exploratory testing, live UI testing through an MCP browser, performance and acceptance testing. Not for this: concurrency, debugging-protocol, devops-cicd, playwright-cli, security-baseline, security-testing. Called by: laravel-pro.
- **playwright-cli** · everywhere, name only · Claude or `/playwright-cli` · ~3,030t. Owns the playwright-cli tool and Playwright test running: commands, its Brave safety rules, mocking, tracing. Not for this: website-testing.
- **verification-gates** · everywhere, name only · Claude or `/verification-gates` · ~1,050t. Owns completion evidence and blocking gates: machine-checkable pass/fail criteria an output must meet before the next stage, or before "done", is claimed. Not for this: devops-cicd, tdd, website-testing. Hands over to: code-quality. Called by: git-guardrails, git-workflow, project-pipeline.

### Security

- **security-baseline** · everywhere, name only · Claude or `/security-baseline` · ~950t. Owns the preventive security rules: input validation, authentication and authorisation, sessions, uploads, secrets, dependency hygiene, and the per-PR security checklist. Not for this: api-design, security-testing.
- **security-testing** · everywhere, name only · Claude or `/security-testing` · ~650t. Owns attacking your own web app to find security bugs: the reasoning-layer code read (authorisation, IDOR, trust boundaries, business logic, resource exhaustion), input-abuse probes, DAST scanners and dependency audits, testing a live system safely, and the security finding format with expected-behaviour contracts. Not for this: code-review, security-baseline, website-testing. Hands over to: owner-log.

### Review and ship

- **code-review** · everywhere, name only · Claude or `/code-review` · ~870t. Owns hostile reading of a change: finding defects, the severity taxonomy, per-change-type checklists and the rejection format. Not for this: code-quality, concurrency, debugging-protocol, security-baseline. Called by: agent-orchestration.
- **git-workflow** · everywhere, name only · Claude or `/git-workflow` · ~920t. Owns git conventions: branching model, atomic commits, commit messages, PR discipline, merge order, conflict resolution, history hygiene. Not for this: git-guardrails. Hands over to: agent-orchestration, verification-gates. Called by: project-pipeline.
- **git-guardrails** · everywhere, name only · Claude or `/git-guardrails` · ~900t. Owns mechanical git safety: hooks that block dangerous commands (push to main, reset --hard, clean -f, branch -D, force push) before they run. Not for this: git-workflow. Hands over to: verification-gates.
- **devops-cicd** · everywhere, name only · Claude or `/devops-cicd` · ~1,140t. Owns shipping: CI pipelines, environments, Docker, deployment strategies, rollback, observability, alerts, operational readiness. Not for this: debugging-protocol, tdd, verification-gates, website-testing. Called by: project-pipeline.
- **hookify** · plugin, on demand · `/hookify` commands · ~1,490t. This skill should be used when the user asks to "create a hookify rule", "write a hook rule", "configure hookify", "add a hookify rule", or needs guidance on hookify rule syntax and patterns.

### Agents and retros

- **agent-orchestration** · everywhere, name only · Claude or `/agent-orchestration` · ~1,360t. Owns multi-agent topology: splitting work into agent-sized tasks, roles, handoff briefs, parallelisation rules - only once spawning agents is justified (single agent is the default). Not for this: owner-log, verification-gates. Hands over to: code-review, requirements-to-spec. Called by: git-workflow, requirements-to-spec.
- **retro** · everywhere, name only · you only (`/retro`) · ~950t. Owns the retrospective on a coding session's environment: what in navigation, automated checks, coding standards, AGENTS.md, tool economy, no-op instructions or information access made the agent slower or wrong, presented by severity, with accepted findings written where owner-log routes them. Not for this: code-review. Hands over to: writing-for-agents. Called by: project-pipeline.

43 skills in this mirror.
<!-- END generated skill map -->
