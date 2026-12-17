#!/usr/bin/env python3
"""Fill a project with the template skeleton for a tier. Never overwrites.

  python3 -I scaffold.py --project DIR --tier standard --name "Shop" \
      --description "One line." [--license MIT --holder "Name"] \
      [--set ACTIVE="I-001 foundation"] [--dry-run]

Layers: base + quick | base + standard | base + standard + full.
Template names starting with "dot-" become "." (dot-claude -> .claude), so the
templates stay inert inside the claude-config repo. <!--if:t1,t2--> ... <!--endif-->
blocks are kept only for the chosen tier. .gitkeep is written only into folders
that would otherwise be empty. Prints a report; exit code 0 even when files exist.
"""
import argparse, datetime, json, os, re, shutil, stat, sys

TEMPLATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "template")
LAYERS = {"quick": ["base", "quick"], "standard": ["base", "standard"],
          "full": ["base", "standard", "full"]}
ORDER = ["quick", "standard", "full"]
IF_BLOCK = re.compile(r"<!--if:([a-z,]+)-->\n(.*?)<!--endif-->\n", re.S)


def dest_rel(rel):
    return os.path.join(*["." + p[4:] if p.startswith("dot-") else p for p in rel.split(os.sep)])


def render(text, tier, values):
    text = IF_BLOCK.sub(lambda m: m.group(2) if tier in m.group(1).split(",") else "", text)
    for k, v in values.items():
        text = text.replace("{{" + k + "}}", v)
    return text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", required=True)
    ap.add_argument("--tier", choices=ORDER, default="standard")
    ap.add_argument("--name", required=True)
    ap.add_argument("--description", default="")
    ap.add_argument("--license", choices=["none", "MIT"], default="none")
    ap.add_argument("--holder", default="")
    ap.add_argument("--set", action="append", default=[], help="KEY=VALUE placeholder")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    project = os.path.realpath(a.project)
    os.makedirs(project, exist_ok=True)
    today = datetime.date.today()
    first = "SPEC.md" if a.tier == "quick" else "intents/I-001-foundation"
    values = {"PROJECT_NAME": a.name, "DESCRIPTION": a.description or "<one-line description>",
              "DATE": today.isoformat(), "YEAR": str(today.year), "HOLDER": a.holder,
              "ACTIVE": first, "STAGE": "intent", "NEXT": "owner accepts the intent"}
    for kv in a.set:
        k, sep, v = kv.partition("=")
        if not sep:
            sys.exit(f"bad --set {kv!r}")
        values[k] = v

    manifest_path = os.path.join(project, ".claude", "project-setup.json")
    try:
        previous = json.load(open(manifest_path))
    except (OSError, ValueError):
        previous = {}
    old_tier = previous.get("tier")
    if old_tier and ORDER.index(a.tier) < ORDER.index(old_tier):
        sys.exit(f"project is tier {old_tier}; refusing to scaffold the smaller tier {a.tier}")

    created, present, keeps, notes = [], [], [], []
    files = []
    for layer in LAYERS[a.tier]:
        root = os.path.join(TEMPLATE, layer)
        for dirpath, _, names in os.walk(root):
            for n in sorted(names):
                src = os.path.join(dirpath, n)
                files.append((src, dest_rel(os.path.relpath(src, root))))
    if a.license == "MIT":
        files.append((os.path.join(TEMPLATE, "licenses", "MIT"), "LICENSE"))

    for src, rel in files:
        if os.path.basename(rel) == ".gitkeep":
            keeps.append(rel)
            continue
        dst = os.path.join(project, rel)
        if os.path.lexists(dst):
            present.append(rel)
            continue
        created.append(rel)
        if a.dry_run:
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(src, encoding="utf-8") as f:
            text = render(f.read(), a.tier, values)
        with open(dst, "w", encoding="utf-8") as f:
            f.write(text)
        if os.stat(src).st_mode & stat.S_IXUSR:
            os.chmod(dst, os.stat(dst).st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)

    for rel in keeps:
        d = os.path.join(project, os.path.dirname(rel))
        planned = any(c.startswith(os.path.dirname(rel) + os.sep) for c in created)
        has_content = os.path.isdir(d) and any(e != ".gitkeep" for e in os.listdir(d))
        if planned or has_content or os.path.exists(os.path.join(d, ".gitkeep")):
            continue
        created.append(rel)
        if not a.dry_run:
            os.makedirs(d, exist_ok=True)
            open(os.path.join(d, ".gitkeep"), "w").close()

    # Things the skill (Claude) must resolve with the owner; never done silently here.
    if a.tier != "quick" and os.path.exists(os.path.join(project, "SPEC.md")):
        notes.append("upgrade: SPEC.md exists -> propose moving it into intents/I-001-*/ (intent/spec/plan); ask first")
    legacy = [os.path.relpath(os.path.join(d, n), project) for d, _, ns in os.walk(os.path.join(project, "docs"))
              for n in ns if n == "_template.md"]
    if os.path.isdir(os.path.join(project, "intents", "_template")):
        legacy.append("intents/_template/")
    if legacy:
        notes.append("upgrade (D10): templates now live in docs/_templates/; delete the old copies after "
                     "checking they hold no local edits: " + ", ".join(sorted(legacy)))
    if a.tier != "quick" and os.path.exists(os.path.join(project, "TROUBLESHOOTING.md")):
        notes.append("upgrade: TROUBLESHOOTING.md -> docs/how-to/troubleshooting/<area>.md; ask first")
    if old_tier and old_tier != a.tier and "AGENTS.md" in present:
        notes.append(f"AGENTS.md/README.md were written for tier {old_tier}: update their tier-specific "
                     f"sections to match the {a.tier} template (diff against the template; keep the owner's edits)")
    settings = os.path.join(project, ".claude", "settings.json")
    if ".claude/settings.json" in present:
        try:
            s = open(settings).read()
            if "session-start.sh" not in s:
                notes.append(".claude/settings.json exists without the session-start hook -> offer to merge it")
        except OSError:
            pass
    if "AGENTS.md" in created and os.path.exists(os.path.join(project, "CLAUDE.md")) and "CLAUDE.md" in present:
        notes.append("CLAUDE.md already exists: make sure it imports @AGENTS.md (else AGENTS.md is not loaded)")
    for legacy in ("owner-log", "plan/decisions.md", "docs/changelog/CHANGELOG.md"):
        if os.path.exists(os.path.join(project, legacy)):
            notes.append(f"legacy layout: {legacy} -> report it; migrate only if the owner asks")

    if not a.dry_run:
        os.makedirs(os.path.dirname(manifest_path), exist_ok=True)
        history = previous.get("history", [])
        if old_tier:
            history.append({"tier": old_tier, "date": previous.get("date")})
        with open(manifest_path, "w") as f:
            json.dump({"tier": a.tier, "date": today.isoformat(), "history": history[-10:]}, f, indent=2)
            f.write("\n")

    mode = "DRY RUN " if a.dry_run else ""
    print(f"{mode}tier={a.tier} (was {old_tier or 'none'}) project={project}")
    print(f"created ({len(created)}): " + (", ".join(created) or "-"))
    print(f"already present, untouched ({len(present)}): " + (", ".join(present) or "-"))
    for n in notes:
        print("NOTE " + n)


if __name__ == "__main__":
    main()
