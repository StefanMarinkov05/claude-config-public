# Architecture

<!-- The big picture, kept short. Each hard choice is an ADR: link it, don't repeat it.
     Contexts and their language live in GLOSSARY-MAP.md. -->

Last reviewed: <YYYY-MM-DD>

## Context (C4 level 1)
<!-- The system, its users and the external systems it talks to. -->
```mermaid
flowchart LR
  user[<User>] --> sys[<System>]
  sys --> ext[<External system>]
```

## Containers (C4 level 2)
<!-- Deployable units and data stores, with the protocol between them. -->

## Bounded contexts
| Context | Owns | Talks to | How | Glossary |
|---|---|---|---|---|

## Cross-cutting concerns
<!-- Auth, observability, configuration, error handling: one line each, with a link. -->

## Key decisions
- [ADR-NNNN](../adr/NNNN-….md): <one line>
