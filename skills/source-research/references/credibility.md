# Credibility: tiers, checks, critique format

## Evidence tiers
| Tier | What | Notes |
|---|---|---|
| **1** | Peer-reviewed at a top venue (CORE A*/A, or the field's flagship journal) **with** artifacts (code/data) or independent replication; systematic reviews | still read critically: top venues publish oversold papers too |
| **2** | Other peer-reviewed work (CORE B, workshops, journals); official standards (IETF RFC, W3C, NIST, OWASP); vendor docs **about how their own product works**; Jepsen-style independent tests | |
| **3** | Preprints (arXiv, SSRN, bioRxiv) with no published version; established engineering blogs; practitioner talks; vendor benchmarks **of their own product** | label "preprint, unreviewed"; in fast fields this is the frontier, so use it, but never as the only support for a decision |
| **4** | Medium/Substack posts without evidence, marketing pages, forum answers, LLM-generated summaries, unattributed claims | leads to follow, not evidence |

**Raising or lowering a tier:**
- Up one: independent replication; public peer reviews that the paper survived; artifact badges.
- Down one: retraction, or serious PubPeer/OpenReview objections left unanswered; a conflict of interest (the authors sell the thing they evaluate); n too small for the claim.
- **Affiliation is a tiebreaker only.** A famous lab is not evidence; a method, data and replication are.

## Venue check (every paper)
1. Run `scripts/venue-check.py <arXiv-id | DOI | "title">`. It asks Semantic Scholar and DBLP whether a published version exists, and where.
2. Workshop vs main track: a workshop of a top conference is not the conference (tier 2-3).
3. Look up the venue in the CORE portal when you're unsure of its rank. Predatory venues and publishers (endless special issues, acceptance within days) count as tier 4.
4. Check OpenReview when the venue uses it: the reviews and the author responses are often the best critique available.

## Oversell red flags (check each in a full read)
- **Claim vs evidence:** the title or abstract claims more than the experiments show ("solves", "human-level", "general") with one dataset, one model or one run.
- **Baselines:** weak, outdated or untuned baselines; no ablation of the claimed component; their method tuned, the baselines at defaults.
- **Statistics:** no variance, confidence intervals or seeds; differences inside the noise; p-hacking signs (many metrics, one reported); tiny n.
- **Benchmarks:** contamination risk (the benchmark is older than the model's training cutoff); a benchmark the authors made themselves; cherry-picked subsets or examples.
- **Generalisation:** results on toy or synthetic tasks presented as real-world; one language or stack only.
- **Reproducibility:** no code, data or prompts; versions or model snapshots unspecified; an API model that has since changed.
- **Conflicts:** vendor authors evaluating their own product; funding by the vendor; no limitations section, or limitations that are trivial.
- **Citation laundering:** a key claim rests on a citation that doesn't actually say it. Spot-check the 1-2 citations that carry the argument.

## `critique.md` format (one per fully read paper)
```markdown
# <Title> — <venue/year or "preprint">  · tier N · read: full (YYYY-MM-DD)
Link: <url> · PDF: ./paper.pdf

## Claims (the paper's own words, with §/figure)
1. …

## Evidence per claim (evidence tags as in research-critique: [full] [section §x] [abs] [code file:line] [inferred])
- Claim 1: … supported by <table/figure>, setup …, n=…, baseline …

## Oversell check
- <each red flag above that applies, with the §/table that shows it; "none found" is a valid result>

## Verdict: defensible | partly defensible | oversold
<2-4 sentences: what you would rely on, and what you would not>

## Meaning for our question
<how this changes the answer, and under which conditions>
```
