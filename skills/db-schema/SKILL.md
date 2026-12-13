---
name: db-schema
description: Use when changing a Prisma schema (a table, a column, an index, a relation) or running Prisma's commands (migration, client generation, Studio, reset). Covers the guarded migration commands, reading the generated SQL before it runs, a database another tool shares, Better Auth's tables, and the checks.
---

# DB Schema (Prisma)

A schema change is a migration someone will replay on every database. Its SQL is read before it runs, and the
commands that can drop a database run only where the project allows them.

## 0. The project's addendum

Read `.claude/skill-addenda/db-schema.md` at the root of the project if it exists: it names the schema file, the
package scripts (with their environment file and guard), whether another tool shares the database, and the
project's tables, and wins over this skill wherever the two differ. Without one, take them from the project's
`CLAUDE.md`. Where neither says, follow this skill.

## 1. The rules that hold everywhere

- Every Prisma command runs from the folder that holds `prisma/` and reads the right environment file
  (`dotenv -e .env.local -- prisma …`, or the package script that does it). A bare `prisma` command reads whatever
  `DATABASE_URL` the shell has, which may be a remote database.
- **`prisma migrate dev` and `prisma migrate reset` can drop the database** without asking much (a drift, a table
  Prisma does not know). Run them only through the project's guarded script, only on a local database, and never
  when another tool (EF Core, a second app) owns tables in the same database: Prisma sees those tables as a drift.
- A reset erases every local row: ask the user before running one.
- `prisma db push` syncs without a migration: for a prototype only, never on a database with a migration history.

## 2. The workflow

1. Edit the schema file.
2. Create the migration:
   - **The database is Prisma's alone, and local**: the project's guarded script for `migrate dev --name <snake_case>`
     (it also generates the client).
   - **Another tool shares the database, or the script is missing**: write the SQL without touching the database,
     `prisma migrate diff --from-config-datasource --to-schema prisma/schema.prisma --script > prisma/migrations/<timestamp>_<name>/migration.sql`,
     then `prisma generate`.
3. **Read the migration's SQL.** Remove any `DROP` nobody asked for, check it touches no table another tool owns,
   and that a new non-null column has a default or a backfill. Summarize it to the user.
4. Apply it: `migrate dev` already did; otherwise `prisma migrate deploy`.
5. Generate the client if step 2 did not (`prisma generate`); a `git pull` that changed the schema needs it too.

## 3. Better Auth

When the project uses Better Auth, its models (`user`, `session`, `account`, `verification`, and the plugins'
tables) are its own: never remove or rename one of their fields. A field the application adds to `user` is declared
to Better Auth as an additional field. Check a change against the installed version's documentation.

## 4. Inspecting

`prisma studio` runs in the background (it does not return); give the user its address
(<http://localhost:5555> by default).

## 5. Check

```bash
pnpm typecheck   # the regenerated client compiles
pnpm test        # including the tests that replay the migrations, if the project has them
```
