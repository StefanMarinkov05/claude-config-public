# Documentation

Organised by [Diátaxis](https://diataxis.fr/): each kind of document has one job.

| Folder | Job | Answers |
|---|---|---|
| `tutorials/` | learning by doing | "Teach me" |
| `how-to/` | solving one task (incl. `how-to/troubleshooting/`) | "How do I…?" |
| `reference/` | how the system works now | "What is…?" |
| `explanation/` | why it is the way it is | "Why…?" |
| `adr/` | decisions that are hard to reverse | "Why did we choose…?" |

A folder is created when its first real document is written, not before; until then it doesn't exist.

## Templates
Every template lives in [_templates/](_templates/). Copy it to the folder where documents of that kind live (create the folder, with its index from `_templates/` if there is one), rename it, and keep its header comment's rules.

| Document | Template | Goes to |
|---|---|---|
| Intent / spec / plan | [_templates/intent/](_templates/intent/) | `intents/I-NNN-<kebab>/` |
| Tutorial | [_templates/tutorial.md](_templates/tutorial.md) | `tutorials/` |
| How-to | [_templates/how-to.md](_templates/how-to.md) | `how-to/` |
| Troubleshooting entry | [_templates/troubleshooting.md](_templates/troubleshooting.md) (index: [troubleshooting-index.md](_templates/troubleshooting-index.md)) | `how-to/troubleshooting/<area>.md` |
| Reference | [_templates/reference.md](_templates/reference.md) | `reference/` |
| Explanation | [_templates/explanation.md](_templates/explanation.md) | `explanation/` |
| ADR | [_templates/adr.md](_templates/adr.md) (index: [adr-index.md](_templates/adr-index.md)) | `adr/NNNN-<kebab>.md` |
| Glossary entry | format in the domain-modeling skill (`GLOSSARY-FORMAT.md`) | - |
| Changelog line | top of [../CHANGELOG.md](../CHANGELOG.md) | - |
| Pull request / issue | [../.github/](../.github/) (`PULL_REQUEST_TEMPLATE.md`, `ISSUE_TEMPLATE/`) | - |
| Path-scoped agent rule (`.claude/rules/`) | `~/.claude/skills/project-setup/template/snippets/claude-rule.md` | - |
<!--if:full-->
| Runbook | [_templates/runbook.md](_templates/runbook.md) (index: [runbooks-index.md](_templates/runbooks-index.md)) | `how-to/runbooks/` |
| Architecture / threat model / NFRs / test strategy | the files themselves are the templates (fill in place) | where they are |
<!--endif-->

What is being built lives in [../intents/](../intents/README.md); domain terms in `../GLOSSARY.md`.
