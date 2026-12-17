---
name: agent-orchestration
description: "Owns multi-agent topology: splitting work into agent-sized tasks, roles, handoff briefs, parallelisation rules - only once spawning agents is justified (single agent is the default). Use when designing or fixing a multi-agent pipeline, writing subagent prompts, personas or `.claude/agents` files, designing user-facing LLM agents, or deciding whether and how to split work across subagents or sessions. Also owns the build-time dev-team agent files and runtime LangGraph agent design (references). Not for one session's handoff notes (owner-log / HANDOFF.md) or stage pass/fail criteria (verification-gates)."
---

# Agent Orchestration: Running an AI Dev Team

A multi-agent pipeline is a distributed system where every node hallucinates occasionally. Design for verification and small blast radius, not for trust.

## Default: one agent

One session with good tools and the gates (verification-gates) is the default. Spawning costs many tokens, spends the owner's session usage and rarely saves real time. **Spawn only for**:
- **isolation**: reading untrusted content (quarantine-reader) or keeping a reviewer free of the author's reasoning;
- **context**: work that would otherwise overflow one context window;
- **an explicit request** from the owner (e.g. a dev-team setup they want to learn or run).

Before spawning, say **why, how many and which model** (the cheapest that fits) and ask. Everything below applies once that bar is met. A supervisor costs roughly three single-agent calls per turn; don't put one on a two-step job, where a sequential chain with a terminal reviewer is cheaper.

## Team topology (once multi-agent is justified)

Start with the smallest team that has separated concerns - 4 roles, one orchestrator:

- **Planner**: turns a requirement into a task DAG with contracts (see requirements-to-spec skill). Writes, never codes.
- **Implementer(s)**: one task at a time, owns only the files in its task scope. Can run in parallel when tasks don't share files.
- **Reviewer**: adversarial reader (see code-review skill). Never fixes - only rejects with a defect list; fixes go back to the implementer. Separating author from fixer keeps the reviewer honest.
- **Tester**: writes/runs tests against the *contract*, not against the implementation. Ideally never sees the implementation before writing tests (prevents tests that enshrine bugs).
- **Orchestrator** (you or a coordinating agent): routes work, enforces gates (see verification-gates skill), owns the merge.

Add roles only when a failure class demands it: debugger (recurring broken builds), security reviewer (before any deploy), docs agent (drift in READMEs). Every added agent adds handoff cost - the same rule as human teams.

## Task decomposition rules

- Agent-sized task = completable in one focused session with **all needed context in the task file**: goal, contract (exact interfaces/types/endpoints), file scope (may touch / must not touch), done-criteria (checkable), and pointers to relevant docs.
- Decompose along **interface boundaries**, not effort: two tasks sharing a file must be serialized; tasks touching disjoint files can parallelize.
- Contract-first: the planner freezes interfaces (function signatures, API shapes, DB schema) *before* parallel implementation starts. Parallel agents integrating against guessed interfaces is the #1 source of merge chaos.
- Each task ends in a **verifiable artifact**: code + passing tests + updated task file with status. "I refactored some things" is not an artifact.

## Handoff protocol

All coordination through **files on disk, not conversation memory** (handoff rules: owner-log):
- the intent's `plan.md` **Tasks** (`T-n`) - the planner writes them, the implementer ticks status
- the intent's `spec.md` **Decisions** - one line + reason for every judgment call an agent makes; above owner-log's ADR bar, an ADR
- the intent's `spec.md` **Design** - the frozen contracts for this work (stable, cross-feature contracts live in `docs/reference/`)
- Each agent's first action: read its intent's `spec.md` + `plan.md`. Last action: tick its task and write what was assumed and what's open (plan.md, or `HANDOFF.md` Open when it crosses intents).

## Orchestration loop

1. Planner produces task DAG → you review the plan (cheapest intervention point - a bad plan multiplies through every agent).
2. Dispatch ready tasks (dependencies met, files unlocked) to implementers, in parallel where safe - each parallel agent in its own git worktree (see git-workflow), never sharing a working directory. For high-uncertainty tasks (one-way doors, novel algorithms - never routine CRUD), and only with the owner's OK, dispatch **competitively**: same contract to 2 implementers with different approach hints; the reviewer compares against the contract and picks or splices. 2x token cost, justified exactly when design is genuinely unclear.
3. Each completed task passes the verification gate (build + tests + scope check) → reviewer → tester. Failures route back with the defect list attached; the implementer gets the *original task + defects*, not a fresh vague prompt.
4. Two consecutive failed fix attempts on the same task = escalate to you. Agents looping on their own bug burn tokens and often make it worse - that's the human-attention trigger.
5. Merge in dependency order; run the full suite after each merge, not just per-task tests.

## Model routing (cost/quality)

Reasoning at the top, execution at the bottom. Strongest model for: planning, review, debugging hard failures, security - judgment-heavy, error-expensive. Cheaper/faster model for: boilerplate implementation against a tight contract, test scaffolding, doc updates; the smallest tier only for mechanical extraction or formatting. A tight contract is what makes cheap models safe; vague tasks need expensive models, and poorly scoped subagent work erases the saving in rework.

## Two agent systems (never conflate)

- **Build-time**: Claude Code agents that build the app (roles, routing, the paste-ready `.claude/agents/<name>.md` generator) - `references/build-time-team.md`.
- **Runtime**: agents the app's users talk to, in LangGraph (pattern choice, typed state and reducers, checkpointing, loop breakers, tracing) - `references/runtime-langgraph.md`.

The principles rhyme but the constraints differ: build-time optimises for the owner's token budget and code quality; runtime for user latency, reliability and per-request cost.

## Failure modes and their fixes

- **Confident integration of garbage** → gates are missing or advisory; make them blocking (verification-gates).
- **Agents overwriting each other** → file-scope not enforced; serialize or re-split tasks.
- **Drift from the plan** → agents making silent scope decisions; require spec.md Decisions entries and reject out-of-scope diffs.
- **Context bloat/loss across steps** → handoffs via chat history instead of spec.md, plan.md and HANDOFF.md (owner-log).
- **Reviewer rubber-stamping** → reviewer sees the implementer's reasoning; give the reviewer only code + contract, not the sales pitch.

## Starting rule

Single agent first. If a pipeline is justified, v1 = planner → 1 implementer → reviewer → tester on a small real feature. Measure where it breaks; add parallelism and roles from evidence. Building the 10-agent org chart first is the agent version of premature microservices.
