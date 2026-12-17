#!/usr/bin/env bash
#
# Publish a CV-free snapshot of this skill library to the public mirror.
#
#   ./sync-public.sh                 # rebuild + push the public repo
#   ./sync-public.sh --dry-run       # build the snapshot, don't push
#
# How it works: builds a fresh copy of the repo in a scratch directory,
# deletes the private skills (skills/cv-and-applications/, skills/interview/)
# before they are ever committed, patches the doc mentions of them, then force-pushes ONE new commit as
# the entire history of the public repo. No shared git history with the
# private repo — the CV data (name, phone numbers, address, photo) never
# exists in any commit the public repo can reach, not even an old one.
#
# This means the public repo's history is NOT incremental — every run
# replaces it wholesale. That's deliberate: incremental history is exactly
# what would let a future accidental CV commit linger in the public log
# after being "removed" in a later commit.

set -euo pipefail

cd "$(dirname "$0")"

PUBLIC_REMOTE="git@github.com:StefanMarinkov05/claude-config-public.git"
DRY_RUN=false
[ "${1:-}" = "--dry-run" ] && DRY_RUN=true

SCRATCH=$(mktemp -d)
trap 'rm -rf "$SCRATCH"' EXIT

echo "Building snapshot in $SCRATCH ..."

# Only copy what git actually tracks here — this automatically respects
# .gitignore, so credentials/transcripts/caches are never even considered.
git ls-files -z | rsync -a0 --files-from=- . "$SCRATCH"

# --- Private skills that must never reach the public repo. ----------------
#   cv-and-applications: CV data (name, phone numbers, address, photo)
#   interview:           interview coaching built on the owner's personal notes
#                        (risks, open CV inconsistencies, private rules)
#   critical-observer:   a personal behaviour profile of the owner (life skill)
PRIVATE_SKILLS=(cv-and-applications interview interview-handbook it-sector-analyst study-guide-builder critical-observer)
for s in "${PRIVATE_SKILLS[@]}"; do
  rm -rf "$SCRATCH/skills/$s"
done
# Skills that are symlinks point into another repo (the private zarathustra repo's career skills and
# pipeline commands). They are never part of this library: drop every one, whatever its name.
find "$SCRATCH/skills" -maxdepth 1 -type l -print -delete | sed 's|^|dropped symlinked skill: |'

# --- Private files. settings.json holds the permission list (project paths), the auto-mode
#     environment (where secret files live) and personal UI choices; backups may hold old text.
#     A filtered copy would drift, so it is not published at all. ---------------------------
rm -f "$SCRATCH/settings.json"
find "$SCRATCH" -name '*.bak*' -not -path '*/.git/*' -print -delete | sed 's|^|dropped backup: |'

# --- Guard: refuse if a private skill or its content survived. -----------
for s in "${PRIVATE_SKILLS[@]}"; do
  if [ -e "$SCRATCH/skills/$s" ]; then
    echo "ABORT: private skill '$s' survived the exclusion." >&2
    exit 1
  fi
done
if grep -rln 'profile/interview-notes.md' "$SCRATCH" --exclude-dir=.git --exclude='sync-public.sh'; then
  echo "ABORT: a file above references the private interview notes." >&2
  exit 1
fi

# --- Guard: refuse if settings or a personal e-mail address survived. ----
if [ -e "$SCRATCH/settings.json" ] || grep -rlEI '[A-Za-z0-9._%+-]+@gmail\.com' "$SCRATCH" --exclude-dir=.git; then
  echo "ABORT: settings.json or a personal e-mail address is in the snapshot (files above)." >&2
  exit 1
fi

# --- Guard: refuse if anything CV-shaped survived the deletion. -----------
if find "$SCRATCH" -iname '*cv*' -o -iname '*resume*' | grep -q .; then
  echo "ABORT: a CV-shaped file survived the exclusion:" >&2
  find "$SCRATCH" -iname '*cv*' -o -iname '*resume*' >&2
  exit 1
fi

# --- Patch the doc mentions so the public index doesn't dangle. ----------
python3 - "$SCRATCH" <<'PYEOF'
import re, sys
root = sys.argv[1]

skills_readme = f"{root}/skills/README.md"
with open(skills_readme, encoding="utf-8") as f:
    text = f.read()

# The skill map names every skill the owner has; the mirror ships fewer (private and symlinked
# skills are dropped above). Remove each one it does not ship from the map, the two tables and
# the chain lists, so nothing in the public index dangles. Plugin skills stay: they are public.
import os
listed = re.findall(r"^- \*\*([\w:-]+)\*\* · (.*?) · ", text, flags=re.M)
shipped = {d for d in os.listdir(f"{root}/skills") if os.path.isdir(f"{root}/skills/{d}")}
gone = {n for n, where in listed if n not in shipped and not where.startswith("plugin")}
lines = []
for line in text.split("\n"):
    m = re.match(r"^- \*\*([\w:-]+)\*\* · ", line)
    if m and m.group(1) in gone:
        continue
    if line.startswith("| ") and any(f"`{n}`" in line for n in gone):
        continue
    if m:
        def prune(mm):
            keep = [x for x in mm.group(2).split(", ") if x not in gone]
            return f" {mm.group(1)}: {', '.join(keep)}." if keep else ""
        line = re.sub(r" (Not for this|Hands over to|Called by): ([^.]*)\.", prune, line)
    lines.append(line)
text = "\n".join(lines)
# A stage heading whose skills were all removed.
text = re.sub(r"### [^\n]+\n+(?=### |\d+ skills;)", "", text)
text = re.sub(r"\n\d+ skills; loading every SKILL\.md once would cost about [^\n]*",
              f"\n{len(listed) - len(gone)} skills in this mirror.", text)
print(f"skill map: dropped {len(gone)} skills the mirror does not ship")
with open(skills_readme, "w", encoding="utf-8") as f:
    f.write(text)
print("patched skills/README.md")
PYEOF

# --- Top-level README: note the exclusion explicitly rather than silently
#     having a skill vanish with no explanation. -----------------------
cat >> "$SCRATCH/README.md" <<'EOF'

## What this public mirror excludes

This is a filtered copy of a private repo. `skills/cv-and-applications/` —
personal CV/job-application material (contact details, a photo) — and
`skills/interview/` — interview coaching built on personal notes —, the other
career skills, the personal `critical-observer` skill, `settings.json` and any
`*.bak*` backup are deliberately not published here, in this commit or any other. The mirror is
rebuilt from scratch and force-pushed as a single commit each time, so
excluded material never enters this repo's history at all.
EOF

# --- Guard: no credential-shaped strings, same check sync-skills.sh uses.
#     Excludes sync-skills.sh/sync-public.sh themselves, which legitimately
#     contain this exact regex as their own detection pattern. -------------
if grep -rnE '(sk_live_|sk_test_|whsec_|ghp_|github_pat_|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY)' "$SCRATCH" \
   --exclude-dir=.git --exclude='sync-skills.sh' --exclude='sync-public.sh' ; then
  echo "" >&2
  echo "ABORT: the snapshot contains something shaped like a credential." >&2
  exit 1
fi

# --- Build it as one fresh commit, no parent. ------------------------------
(
  cd "$SCRATCH"
  git init -q -b main
  git add -A
  git commit -q -m "Public snapshot of claude-config (auto-generated, excludes career and personal skills, settings.json, backups)"
)

FILE_COUNT=$(git -C "$SCRATCH" ls-files | wc -l | tr -d ' ')
echo "Snapshot built: $FILE_COUNT files."

if $DRY_RUN; then
  echo "Dry run — not pushing. Inspect at: $SCRATCH"
  trap - EXIT   # keep the scratch dir around for inspection
  exit 0
fi

git -C "$SCRATCH" push --force "$PUBLIC_REMOTE" main:main
echo "Pushed to $PUBLIC_REMOTE"

# Marks "synced as of now" for hooks/remind-public-sync.sh, which otherwise
# has no way to tell a fresh push apart from one that's overdue.
date +%s > /tmp/claude-last-public-sync
