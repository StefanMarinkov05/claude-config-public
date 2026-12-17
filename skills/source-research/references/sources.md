# Where to look: a source catalogue

Pick the classes the question needs, then the names in each. This list exists so no session has to rederive it.
**Tier** refers to `credibility.md`. Lists are not exhaustive; when a field is missing, find its top venues via the CORE portal or Google Scholar Metrics (see "Indexes").

## 1. Official documentation and vendors (authoritative for their own product)
| Area | Sources |
|---|---|
| AI labs and model APIs | Anthropic (docs.claude.com, anthropic.com/research, engineering blog), OpenAI (platform docs, research, cookbook), Google DeepMind and Google Research, Google AI for Developers (Gemini), Meta AI (FAIR), Microsoft Research and Microsoft Learn, Mistral, Cohere, NVIDIA (developer docs, technical blog), Amazon Science, AWS docs |
| Agent and LLM frameworks | LangChain / LangGraph / LangSmith docs and blog, LlamaIndex, Hugging Face (docs, blog, model and dataset cards), Microsoft AutoGen / Semantic Kernel, CrewAI, DSPy (Stanford), Pydantic AI, Vercel AI SDK, Model Context Protocol spec (modelcontextprotocol.io), OpenAI Agents SDK, Claude Agent SDK |
| Cloud and infrastructure | AWS (docs, Builders' Library, Well-Architected, awslabs/aws-samples on GitHub), Azure Architecture Center, Google Cloud Architecture Center, Cloudflare (docs and blog), Vercel, Netlify, Fly.io, Kubernetes docs, CNCF (landscape, TAG papers), HashiCorp, Docker docs |
| Web and languages | MDN, WHATWG / W3C specs, web.dev, TC39 proposals, Python PEPs and docs, Node.js docs, Rust reference and RFCs, Go blog and proposals, .NET docs, PHP RFCs, Laravel docs, React / Next.js docs, TypeScript handbook |
| Data | PostgreSQL docs and mailing lists, MySQL reference manual, SQLite docs, Redis docs, MongoDB docs, Jepsen analyses (jepsen.io, independent consistency testing) |
| Standards and security | IETF RFCs (rfc-editor.org), NIST (SP 800-series, NVD, AI RMF), OWASP (Top 10, ASVS, Cheat Sheets, LLM Top 10), CISA, MITRE ATT&CK / ATLAS / CWE, ISO summaries, ENISA, BSI (Germany) |
| Payments and others | Stripe docs, Adyen docs, PayPal developer; any vendor's own docs for its product |

## 2. Peer-reviewed venues by field (tier 1-2)
| Field | Conferences | Journals |
|---|---|---|
| Machine learning / AI | NeurIPS, ICML, ICLR, AAAI, IJCAI, COLM, AISTATS, UAI, KDD | JMLR, TMLR, TPAMI, AIJ, JAIR |
| NLP | ACL, EMNLP, NAACL, EACL, COLING (all in the ACL Anthology) | TACL, Computational Linguistics |
| Vision | CVPR, ICCV, ECCV | IJCV, TPAMI |
| Software engineering | ICSE, FSE (ESEC/FSE), ASE, ISSTA, MSR, ICSME, SANER, ICST, RE | TOSEM, TSE, EMSE, JSS, IST |
| Programming languages | PLDI, POPL, OOPSLA (SPLASH), ICFP, ECOOP, CGO | TOPLAS |
| Systems | OSDI, SOSP, NSDI, EuroSys, USENIX ATC, FAST, ASPLOS, ISCA, MICRO, MLSys, SoCC | TOCS |
| Databases and data | SIGMOD, VLDB (PVLDB), ICDE, CIDR, PODS | VLDB Journal, TODS |
| Security and privacy | USENIX Security, IEEE S&P (Oakland), ACM CCS, NDSS, PETS, ACSAC, RAID, EuroS&P, SaTML (ML security) | TDSC, TIFS, TOPS |
| Networking and web | SIGCOMM, NSDI, IMC, CoNEXT, WWW (TheWebConf), WSDM, SIGIR, RecSys | ToN |
| Distributed computing | PODC, DISC, Middleware, ICDCS | TPDS |
| HCI | CHI, UIST, CSCW, IUI, DIS | TOCHI |
| Theory | STOC, FOCS, SODA, ICALP | JACM |
| Health / medicine | (use PubMed, Cochrane systematic reviews; RCT > cohort > case report) | NEJM, Lancet, JAMA, BMJ |

**Not peer-reviewed but often valuable:**
- Practitioner conferences: Black Hat, DEF CON, OWASP AppSec, QCon, Strange Loop archives, KubeCon, PyCon, RustConf, Laracon.
- Workshop papers. These are peer-reviewed, but lighter; treat them as tier 2-3.

## 3. Indexes and venue checks
| Purpose | Sources |
|---|---|
| Find papers | **OpenAlex** (open API, merges preprints with their published versions; used by `venue-check.py`), Google Scholar (and Scholar Metrics for top venues per field), Semantic Scholar (API: `api.semanticscholar.org`), DBLP (computer science; browse by hand, its API is behind bot protection, checked 2026-12-17), ACM Digital Library, IEEE Xplore, USENIX proceedings (open access), ACL Anthology (open), OpenReview (**the reviews are public**, e.g. ICLR and NeurIPS), PMLR (ICML, AISTATS, COLT), NeurIPS proceedings, CVF Open Access, arXiv (preprints), SSRN (economics, law), PubMed (health), Crossref (DOI metadata) |
| Venue quality | CORE conference ranking portal (portal.core.edu.au, A*/A/B/C), Scimago (journals), Google Scholar Metrics h5-index |
| Integrity | Retraction Watch database, PubPeer comments, OpenReview reviews, the paper's artifact badges (ACM "Artifacts Available / Evaluated / Results Reproduced", USENIX artifact evaluation) |
| Trends and papers with code | Hugging Face Papers (the successor to Papers with Code, which shut down in 2025), Semantic Scholar "highly influential citations", Connected Papers / ResearchRabbit (citation graphs) |
| Benchmarks and leaderboards | SWE-bench, HELM (Stanford CRFM), LMArena, Artificial Analysis, Epoch AI, MLPerf. Benchmarks published by vendors about their own products are tier 3 |

## 4. Code and implementations
- **GitHub:** repository search and code search. Look at activity, issues, releases, licence, contributors and tests, not stars. Also awesome-lists, and organisations such as awslabs, microsoft, google, anthropics, langchain-ai, huggingface and meta-llama.
- **Package registries:** PyPI, npm, crates.io, Packagist, NuGet, Maven Central. Use `deps.dev` and OpenSSF Scorecard for health and security signals.
- **Demos and prototypes:**
  - CodePen, StackBlitz, CodeSandbox, Hugging Face Spaces
  - **public Claude artifacts:**
    - the `claude.ai/explore` gallery, opened read-only in a new Brave tab via chrome-devtools-brave
    - WebSearch with `allowed_domains: ["claude.ai"]`, plus `"claude artifact" <topic>` on Reddit, X and blogs
    - org-shared artifacts via `list_artifacts shared_only` / `read_shared_artifact`
  - Link what you find; don't copy it into a project.

## 5. Practitioners and engineering write-ups (tier 3)
- **Company engineering blogs:** Netflix, Uber, Stripe, Shopify, Cloudflare, Discord, Dropbox, Meta, LinkedIn, Airbnb, GitHub, Slack, Figma, Vercel, Fly.io, Honeycomb, Datadog, Google SRE books.
- **Curated:** Martin Fowler, ThoughtWorks Technology Radar, InfoQ, The Morning Paper archive, High Scalability, Simon Willison's blog (LLM tooling), Latent Space, Lilian Weng's blog, Sebastian Raschka, Chip Huyen, Eugene Yan.
- **Discussion, useful for criticism:** Hacker News, lobste.rs, Stack Overflow, r/MachineLearning, r/LocalLLaMA, GitHub issues of the project in question.
