---
name: skill-fit
description: Picks the skills a project needs for its current development phase and writes them as the project's skill profile. Run it yourself, without asking, when the session-start note says the project has no skill profile, when the work has clearly moved to another phase (plan, build, harden, release, maintain), or when the owner says "/skill-fit", "fit the skills", "this project needs X skill".
---

# skill-fit

The owner keeps most skills switched down globally (`"name-only"` in
`~/.claude/settings.json`) to save context. This skill chooses, per project and
phase, which ones get their full description back (`"on"`) and which are
irrelevant (`"off"`). It runs automatically. The owner only hears the result.

## How the layers work

- Global `~/.claude/settings.json` → `skillOverrides`: dev skills `name-only`
  (Claude sees the name and can still invoke it), the always-on trio
  (critical-observer, grilling, transparent-reasoning) `on`, a few plugins `off`.
- Project `.claude/settings.local.json` → `skillOverrides`: only the deltas.
  Claude Code merges them per key over the global map (tested 2026-12-17).
- Values: `on` = name + description. `name-only` = name only, still invocable.
  `user-invocable-only` = hidden from Claude, `/name` still works. `off` = gone.
- Claude Code reloads settings live (seen 2026-12-17): a new profile changes the
  skill listing in the current session, no restart needed.

## Steps

1. **Menu.** Run `~/.claude/skills/skill-fit/catalog.sh "$PROJECT"` (project root
   = git top level, else the working directory). It lists every skill with its
   global and project state and description.
2. **Previous profile.** Read `.claude/skill-profile.json` if it exists: phase,
   reason, and `pins` (the owner's explicit choices, which you must keep).
3. **Signals, cheaply.** Read only what tells you the stack and phase:
   - the stack manifest at the root (composer.json, package.json, pyproject.toml,
     go.mod, Cargo.toml, *.csproj, build.gradle*, Dockerfile, .github/workflows)
   - the project AGENTS.md/CLAUDE.md, then `HANDOFF.md` (root or docs/) and the
     head of README
   - `.claude/project-setup.json` (tier) and the active intent's front-matter
     (`intents/I-NNN-*/`, `stage:`): stage intent/spec → `plan`, plan approved
     or in progress → `build`, tests/hardening tasks → `harden`, PR/release →
     `release`. The intent stage wins over guesses from git history.
   - `git log --oneline -15` and `git status --short | head`
   Don't read source files. That's the point of saving tokens.
4. **Phase.** Pick one and say why in one clause:
   - `plan`: idea, spec or design work, little or no code yet
   - `build`: features being written
   - `harden`: tests, bugs, security, performance
   - `release`: review, CI/CD, deploy, docs
   - `maintain`: occasional fixes on a finished project
5. **Choose.** Budget: at most about 8 skills `on` (each costs ~110 tokens in
   every session).
   - `on`: skills that matter in most sessions of this phase *and* this stack.
     Plan usually means brainstorming, requirements-to-spec, project-planning,
     tech-selection, codebase-design. Build means the stack skill (e.g.
     laravel-pro), tdd, ui-design, database-design, debugging-protocol.
     Harden means tdd, verification-gates, security-baseline, concurrency,
     website-testing, security-testing. Release means code-review, devops-cicd, git-workflow,
     docs-and-comments. Adjust these to the project; they're defaults, not rules.
   - `off`: only skills that would misfire here, like a framework skill for a
     stack the project doesn't use. Leave everything else at the global value;
     don't list it.
   - Skills already `on` globally that are clearly unrelated (the Zarathustra
     career skills inside a code repo, for instance) may be set to
     `name-only` in this project. That saves tokens and they stay usable.
   - Never touch critical-observer, grilling, transparent-reasoning or
     skill-fit. The script refuses them.
   - If the owner asked for a specific skill in this project, record it with `--pin`.
6. **Write.**
   ```
   python3 -I ~/.claude/skills/skill-fit/apply.py --project "$PROJECT" \
     --phase build --reason "Laravel app, features in progress (HANDOFF: cart)" \
     --set laravel-pro=on --set tdd=on --set database-design=on ...
   ```
   It replaces the project's `skillOverrides` with your `--set` entries plus the
   pins, keeps every other key in `settings.local.json`, saves the profile, and
   keeps both files out of git via `.git/info/exclude`.
7. **Tell the owner in one line:** the phase, what's on and what's off. For example: "Skill profile → build: on laravel-pro,
   tdd, database-design; off ui-design." Then carry on with their
   actual task.

## Overrides by the owner

- "always use X here" → `--pin X=on`; "never X here" → `--pin X=off`;
  "stop pinning X" → `--unpin X`.
- For a one-off session the owner can still type `/name` for any skill that isn't `off`.
