#!/usr/bin/env bash
# Print every user-level and project-level skill with its global skillOverrides
# state and description, so skill-fit can choose from the full menu.
#   catalog.sh [PROJECT_DIR]
set -u
proj="${1:-$PWD}"
python3 -I - "$HOME/.claude" "$proj" <<'PY'
import json, os, re, sys
home, proj = sys.argv[1], sys.argv[2]
try:
    glob = json.load(open(os.path.join(home, "settings.json"))).get("skillOverrides", {})
except Exception:
    glob = {}
try:
    local = json.load(open(os.path.join(proj, ".claude", "settings.local.json"))).get("skillOverrides", {})
except Exception:
    local = {}

def desc(path):
    try:
        text = open(path, encoding="utf-8").read()
    except OSError:
        return None
    m = re.match(r"---\n(.*?)\n---", text, re.S)
    if not m:
        return ""
    d = re.search(r"^description:\s*(.*?)(?=^\w[\w-]*:|\Z)", m.group(1), re.S | re.M)
    return " ".join(d.group(1).split()).strip("\"'>| ") if d else ""

seen = set()
for label, root in (("user", os.path.join(home, "skills")), ("project", os.path.join(proj, ".claude", "skills"))):
    if not os.path.isdir(root):
        continue
    for name in sorted(os.listdir(root)):
        if name.startswith(".") or name in seen:
            continue
        d = desc(os.path.join(root, name, "SKILL.md"))
        if d is None:
            continue
        seen.add(name)
        state = glob.get(name, "on")
        proj_state = local.get(name)
        extra = f" -> project:{proj_state}" if proj_state else ""
        print(f"- {name} [{label}; global:{state}{extra}]: {d[:300]}")
PY
