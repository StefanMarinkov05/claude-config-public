# The owner's established stacks

<!-- Moved 2026-12-17 from coding-standards (dissolved). Defaults, not mandates: a project's AGENTS.md wins, and versions age - check current docs before relying on a version-specific note. -->

When a project has no stated stack, these are the owner's defaults (step "established stack" in SKILL.md: default to them and flag deviations):

| Kind of project | Stack |
|---|---|
| Web app (main, current) | Laravel - see the laravel-pro skill |
| Backend / .NET | ASP.NET Core (.NET 8), EF Core, MS SQL Server; clean architecture (onion / n-tier), SOLID, DI, async by default, DTOs at boundaries, FluentValidation, xUnit + integration tests |
| Full-stack personal (TypeScript) | Next.js (App Router), TypeScript strict, Prisma + PostgreSQL, Zustand, Supabase Auth |

Version-specific gotchas recorded so far (verify against the current docs; move each into the project's troubleshooting when that project exists):
- Prisma 7: `datasource.url` lives in `prisma.config.ts`, not in the schema file.
- Supabase: keys have been exposed in client code twice. Only the anon key may reach the client, service keys stay server-only (security-baseline, Secrets).
