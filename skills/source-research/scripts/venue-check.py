#!/usr/bin/env python3
"""Find where a paper was published: arXiv id, DOI or title -> venues, published versions.

Usage: python3 -I venue-check.py 2601.23059 | 10.1145/3794763.3794794 | "paper title"

Primary: OpenAlex (open API, no key; merges a preprint with its published versions).
Secondary: Semantic Scholar (citation counts; rate-limited, so it retries and may be skipped).
DBLP is not queried: its API sits behind bot protection (checked 2026-12-17); browse it by hand.
Sends only the identifier or title, nothing about the user. The tier decision stays with the
reader (../references/credibility.md).
"""
import difflib
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

UA = {"User-Agent": "source-research-venue-check/1.1"}
OA = "https://api.openalex.org/"
S2 = "https://api.semanticscholar.org/graph/v1/paper/"
PREPRINT_SERVERS = ("arxiv", "biorxiv", "medrxiv", "ssrn", "research square", "preprints.org", "techrxiv", "zenodo")


def get(url, tries=3):
    for attempt in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=20) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code == 429 and attempt < tries - 1:
                time.sleep(2 * 2 ** attempt)  # 2 s, 4 s
                continue
            raise


def openalex(q):
    if re.fullmatch(r"\d{4}\.\d{4,5}(v\d+)?", q):
        return get(OA + "works/doi:10.48550/arXiv." + re.sub(r"v\d+$", "", q))
    if q.startswith("10."):
        return get(OA + "works/doi:" + q)
    hits = get(OA + "works?" + urllib.parse.urlencode({"search": q, "per-page": 5}))["results"]
    norm = lambda t: re.sub(r"[^a-z0-9 ]", "", (t or "").lower())
    best = max(hits, key=lambda h: difflib.SequenceMatcher(None, norm(q), norm(h.get("title"))).ratio(), default=None)
    if best and difflib.SequenceMatcher(None, norm(q), norm(best.get("title"))).ratio() >= 0.85:
        return best
    if best:
        print(f"No confident title match (closest: {best.get('title')!r}); not using it.")
    return None


def semantic_scholar(work):
    ids = work.get("ids") or {}
    doi = (work.get("doi") or "").replace("https://doi.org/", "")
    key = "DOI:" + doi if doi else None
    if not key:
        return None
    return get(S2 + urllib.parse.quote(key, safe=":/") + "?fields=citationCount,influentialCitationCount", tries=2)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    q = sys.argv[1].strip()
    try:
        w = openalex(q)
    except Exception as e:
        sys.exit(f"OpenAlex lookup failed ({e.__class__.__name__}: {e}). Search the title in Google Scholar / DBLP by hand.")
    if not w:
        sys.exit("OpenAlex: no match. Search the title in Google Scholar / DBLP by hand.")

    print(f"Title:     {w.get('title')}")
    print(f"Year:      {w.get('publication_year')}   type: {w.get('type')}   cited by: {w.get('cited_by_count')}")
    if w.get("is_retracted"):
        print("RETRACTED: yes  -> tier 4")
    published, preprints = [], []
    for loc in w.get("locations") or []:
        src = loc.get("source") or {}
        name = src.get("display_name") or "?"
        row = f"{name} [{src.get('type') or '-'}]  {loc.get('landing_page_url') or ''}"
        is_preprint = src.get("type") == "repository" or any(p in name.lower() for p in PREPRINT_SERVERS)
        (preprints if is_preprint else published).append(row)
    print("Published versions:" + ("" if published else " none found"))
    for r in published:
        print("  - " + r)
    print("Preprints / repositories:" + ("" if preprints else " none"))
    for r in preprints:
        print("  - " + r)
    if published:
        print("Status:    PUBLISHED -> cite the published version; check the venue's rank (CORE) and main track vs"
              " workshop/Findings")
    else:
        print("Status:    PREPRINT ONLY -> tier 3 (unreviewed) unless a manual Scholar/DBLP search finds a venue")
    try:
        s2 = semantic_scholar(w)
        if s2:
            print(f"Semantic Scholar: {s2.get('citationCount')} citations, {s2.get('influentialCitationCount')} influential")
    except Exception as e:
        print(f"Semantic Scholar: skipped ({e.__class__.__name__})")


if __name__ == "__main__":
    main()
