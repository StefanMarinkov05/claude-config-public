---
name: project-setup
description: "Owns a project's structure and templates: interviews the owner, picks a documentation tier (quick, standard, full), scaffolds AGENTS.md, HANDOFF, intents, docs (templates in docs/_templates/), ADRs, troubleshooting and .claude, then adds git, a GitHub repo, CI, Docker and linters. Safe to re-run; fills gaps only. Use for \"/project-setup\", \"set up this project\", \"new project\", \"scaffold the repo\", \"move to the standard/full tier\". Not for building features (project-pipeline) or a Zarathustra clone (setup)."
---

# project-setup

Design and sources: `~/.claude/skills/project-setup/template/DESIGN.md`. Templates:
`~/.claude/skills/project-setup/template/{base,quick,standard,full}`. Writer: `scaffold.py`
(next to this file). It never overwrites; everything it can't decide is
printed as a `NOTE` for you to resolve with the owner.

## 0. Detect (read-only, cheap)
- Project root: git top level, else the working directory.
- `.claude/project-setup.json` → current tier (a re-run or an upgrade).
- Stack manifests (composer.json, package.json, pyproject.toml, go.mod,
  Cargo.toml, *.csproj, build.gradle*), existing docs layout, git remote.
- Dry run: `python3 -I scaffold.py --project "$ROOT" --tier <guess> --name X --dry-run`
  to see what is missing.

A **re-run** on a project that has its tier and an `intents/` folder skips to step 3.

## 1. Interview (you may grill; stop as soon as the owner says "enough")
1. If the idea is still fuzzy: the **brainstorming** skill, until it's concrete.
2. The **grilling** skill (a recommended answer with every question), covering:
   problem, users, success measure, scope and out-of-scope, constraints, and
   the **tier signals**:
   | Signal | quick | standard | full |
   |---|---|---|---|
   | Expected life | ≤ 2 weeks | weeks–months | ongoing product |
   | Changes/features | 1–5 | several features | many, several areas |
   | Who works on it | owner + 1 agent | owner + agents | several people/teams |
   | Real users / production | no | maybe | yes |
   | PII / compliance / money | no | limited | yes |
   | Bounded contexts | 1 | 1 | 2+ |
   The highest column that two or more signals reach is the tier. If the interview is skipped, the default is **standard**.
3. The **domain-modeling** skill (or `/grill-with-docs`) for domain terms
   (→ GLOSSARY.md) and decisions that meet the ADR bar.
4. **Close:** the project in ≤ 10 bullets, the tier and why. Wait for the owner's yes.

## 2. Scaffold the skeleton
```
python3 -I ~/.claude/skills/project-setup/scaffold.py --project "$ROOT" \
  --tier standard --name "<name>" --description "<one line>" \
  [--license MIT --holder "<git config user.name>"]
```
Only pass `--license MIT` for a public repo (MIT is the default for public).
Report the script's created / present counts in one line. Resolve each `NOTE`:
upgrades (SPEC.md → intents/I-001, TROUBLESHOOTING.md → docs/how-to/troubleshooting/)
and legacy layouts (owner-log/, plan/decisions.md, a giant docs/changelog file):
**propose and ask; never migrate silently.**

## 3. Write the project-specific docs from the interview
Route everything through the write-back table in the new AGENTS.md:
- **AGENTS.md:** fill `## Commands` (only the non-obvious ones), and add rules that
  change agent behaviour: conventions that differ from framework defaults,
  pitfalls, frozen paths. No file maps, stack tours or framework defaults.
  Keep it under 200 lines.
- **First intent:** `intents/I-001-<kebab>/intent.md` from `docs/_templates/intent/` (problem,
  outcome, users and systems, constraints, open questions), plus a row in
  `intents/README.md`. Quick tier: section 1 of `SPEC.md`. Infrastructure or CI
  work that's needed gets its own intent.
- **GLOSSARY.md** and **docs/adr/NNNN-*.md** only for what the interview
  actually settled (written lazily).
- **HANDOFF.md:** Now = the first intent, stage `intent`, next step "owner accepts the intent".

The intent is a gate: don't write `spec.md` until the owner accepts the intent.

## 4. Tooling: one question round, then do it
Use AskUserQuestion once, with a recommendation in each question:
- git: `git init -b main` if missing
- GitHub: create a repo? name (default: the folder name), **private or public**
- the stack's proposed checks for CI (lint, static analysis, tests, build;
  e.g. PHP: Pint + PHPStan + Pest; Node: eslint + tsc + vitest; Python: ruff +
  pytest; .NET: build + test; Gradle: build + test), Docker + compose,
  semgrep, dependabot

Then write what was confirmed. Don't use stored stack templates, because they go stale:
- `.gitignore`: `gh api /gitignore/templates/<Lang> --jq .source`, plus
  `.env`, `.env.*` and `!.env.example`
- `.github/workflows/ci.yml`: actions pinned to a major version or SHA,
  `permissions: contents: read`, a concurrency group with cancel-in-progress,
  dependency caching, and the confirmed checks only
- `Dockerfile` + `compose.yaml`: multi-stage, non-root user, `.dockerignore`
- Check the licence of any new tool before adding it.

## 5. GitHub: only after the explicit yes in step 4
`gh repo create <name> --private|--public --source . --remote origin`. Before the
first commit, check that `.env` and secrets are ignored (`git status --short`).
Commit with no AI attribution, then push.

## 6. Finish
- Run the **skill-fit** skill: phase `plan` (the intent stage maps to the
  skill-fit phase: intent/spec → plan, plan approved → build, …).
- Tell the owner in ≤ 5 lines: the tier, what was created, which tooling, the
  repo URL, and the next gate (accept I-001).

## Rules
- Fill gaps only. Never overwrite or delete the owner's files; anything that
  differs from the template is reported, not "fixed".
- Owner-neutral wording in everything written to the repo.
- One agent owns an intent end to end. Parallel work runs across intents, never across layers.
