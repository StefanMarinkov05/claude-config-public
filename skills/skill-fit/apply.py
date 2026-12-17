#!/usr/bin/env python3
"""Write a project's skill profile.

  python3 -I apply.py --project DIR --phase PHASE --reason "why" \
      --set name=on --set other=off [--pin name=value] [--unpin name]

* The project's skillOverrides block in .claude/settings.local.json is owned by
  skill-fit: it is replaced with --set entries plus the remembered pins. Every
  other key in that file (permissions, outputStyle, ...) is kept untouched.
* Pins are the owner's explicit choices for this project; they survive re-runs
  until --unpin. They live in .claude/skill-profile.json with the phase.
* Only project-level deltas are written: Claude Code merges skillOverrides
  per key over ~/.claude/settings.json (tested 2026-12-17, v2.1.351).
* Both files are kept out of git via .git/info/exclude (never .gitignore).
"""
import argparse, datetime, json, os, subprocess, sys, tempfile

VALID = {"on", "name-only", "user-invocable-only", "off"}
ALWAYS_ON = {"critical-observer", "grilling", "transparent-reasoning", "skill-fit"}


def pairs(items, what):
    out = {}
    for item in items or []:
        name, sep, value = item.partition("=")
        if not sep or value not in VALID or not name:
            sys.exit(f"bad {what} '{item}': use name=" + "|".join(sorted(VALID)))
        out[name] = value
    return out


def write_json(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".tmp-")
    with os.fdopen(fd, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    os.replace(tmp, path)


def known_skills(project):
    names = set()
    for root in (os.path.expanduser("~/.claude/skills"), os.path.join(project, ".claude", "skills")):
        if os.path.isdir(root):
            names |= {n for n in os.listdir(root) if os.path.isfile(os.path.join(root, n, "SKILL.md"))}
    return names


def exclude_from_git(project, rel_paths):
    try:
        git_dir = subprocess.run(["git", "-C", project, "rev-parse", "--absolute-git-dir"],
                                 capture_output=True, text=True, check=True).stdout.strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return
    for rel in rel_paths:
        ignored = subprocess.run(["git", "-C", project, "check-ignore", "-q", rel]).returncode == 0
        if ignored:
            continue
        exclude = os.path.join(git_dir, "info", "exclude")
        os.makedirs(os.path.dirname(exclude), exist_ok=True)
        with open(exclude, "a") as f:
            f.write(f"/{rel}\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", required=True)
    ap.add_argument("--phase", required=True)
    ap.add_argument("--reason", required=True)
    ap.add_argument("--set", action="append")
    ap.add_argument("--pin", action="append")
    ap.add_argument("--unpin", action="append", default=[])
    a = ap.parse_args()

    project = os.path.realpath(a.project)
    sets, new_pins = pairs(a.set, "--set"), pairs(a.pin, "--pin")
    unknown = (set(sets) | set(new_pins)) - known_skills(project)
    if unknown:
        sys.exit("unknown skill(s): " + ", ".join(sorted(unknown)) + " (run catalog.sh)")
    touched = (set(sets) | set(new_pins)) & ALWAYS_ON
    if touched:
        sys.exit("always-on skills are global, leave them out: " + ", ".join(sorted(touched)))

    profile_path = os.path.join(project, ".claude", "skill-profile.json")
    settings_path = os.path.join(project, ".claude", "settings.local.json")
    try:
        old = json.load(open(profile_path))
    except (OSError, ValueError):
        old = {}
    pins = {k: v for k, v in old.get("pins", {}).items() if k not in a.unpin}
    pins.update(new_pins)

    overrides = dict(sorted({**sets, **pins}.items()))
    try:
        settings = json.load(open(settings_path))
    except OSError:
        settings = {}
    except ValueError:
        sys.exit(f"{settings_path} is not valid JSON; fix it first, nothing written")
    if overrides:
        settings["skillOverrides"] = overrides
    else:
        settings.pop("skillOverrides", None)
    write_json(settings_path, settings)

    history = old.get("history", [])
    if old.get("phase"):
        history = (history + [{"phase": old["phase"], "date": old.get("date")}])[-10:]
    write_json(profile_path, {
        "phase": a.phase,
        "date": datetime.date.today().isoformat(),
        "reason": a.reason,
        "overrides": overrides,
        "pins": pins,
        "history": history,
    })
    exclude_from_git(project, [".claude/settings.local.json", ".claude/skill-profile.json"])

    on = [k for k, v in overrides.items() if v == "on"]
    off = [k for k, v in overrides.items() if v == "off"]
    print(f"phase={a.phase}; on: {', '.join(on) or '-'}; off: {', '.join(off) or '-'}"
          + (f"; pinned: {', '.join(pins)}" if pins else ""))


if __name__ == "__main__":
    main()
