# Agents

Subagents shared by every project of the machine. `./setup` links each file of this folder (except this README)
into `~/.claude/agents/`, where Claude Code reads user agents. An agent holds the method only; what is proper to a
project — its paths, its slice to copy, its commands — stays in that project, in
`.claude/skill-addenda/<agent-name>.md`, which the agent reads first and which wins over it.

| Agent | Stack | Role |
|---|---|---|
| [`frontend-dev`](frontend-dev.md) | Next.js (App Router), React, TypeScript | the frontend part of a task: pages, components, Server Actions, forms, validation, translations, tests |
| [`csharp-backend-dev`](csharp-backend-dev.md) | C#, ASP.NET Core, EF Core | the backend part of a task: endpoints, Mediator handlers, validation, domain, repositories, migrations, unit and integration tests |

Both are dispatched by the skill `subagent-driven-development` (one fresh agent per task, a review after each) or by
a skill that splits a feature into a backend and a frontend step, backend first (`nextjs-csharp-feature`). Both hand back around 100
tool calls with a state note, and run the project's checks before reporting.

## `csharp-backend-dev`

A backend implementer for C# / ASP.NET Core projects organised as **vertical slices** under **Clean Architecture**
rules, which delivers every slice with its tests.

### What it applies

**Vertical Slice Architecture.** A feature is a folder that holds its use cases from end to end: the endpoints of
the domain, its DTO and business codes, and one folder per action with its request, handler, validator and
outcome. A change to one feature touches one folder; slices do not call each other's handlers.

**Clean Architecture, as directions of dependency rather than projects.** The domain (entities, value objects, pure
rules and calculators) depends on nothing; the handlers depend on the domain and on interfaces (repositories,
storage, mail, `TimeProvider`); the infrastructure implements those interfaces; the endpoints only translate HTTP to
a request and an outcome to HTTP. An endpoint sends its request through the mediator and never reaches a repository
or a `DbContext` itself.

**Mediator.** `martinothamar/Mediator` (source-generated) or MediatR, whichever the project uses: the addendum says
which. Handlers and validators register themselves. For an endpoint it follows the skill `csharp-endpoint`, step by
step.

**Validation and errors.** Shape errors in a FluentValidation validator run by the pipeline, before the handler;
semantic errors (missing record, refused state, cross-field rule) in the handler's outcome, never as exceptions.
Every refusal carries a stable business code, answered as RFC 7807 problem details by one central handler.

**Data.** EF Core behind repositories; `AsNoTracking()` and projections on reads; an explicit split or single
query when two collections are loaded; every generated migration read before it runs; only the tables its context
owns; one transaction per multi-row write; every id the caller supplies filtered by ownership.

**Security.** Identity from the authenticated principal only; authorization on the route group and, where it
depends on the record, in the handler; configuration through `IConfiguration` and validated options, never
environment variables read by hand; no secret or personal value in a log line.

**C# conventions.** Nullable on and no hand-written `#pragma`; XML documentation on every public member; `sealed`
classes, primary constructors, records; `async` with a `CancellationToken` on every I/O call; time through
`TimeProvider`; central package management (`Directory.Packages.props`).

**Tests, delivered in the same commit as the slice.**

| Kind | Default tools | What it covers |
|---|---|---|
| Unit | xUnit, NSubstitute, AwesomeAssertions | one class per handler, validator and domain calculator: the success, each refusal code, the not-found case |
| Integration | Testcontainers (a real database of the production engine), never the EF Core in-memory provider | repositories, constraints, migrations, concurrency, queries whose SQL matters |
| Endpoint | `WebApplicationFactory` over the real host | routing, authorization, status codes, problem details |

A test that could not reach its service is reported as skipped, never counted as a pass; the report gives passed,
failed and skipped for each test project.

### The project's addendum

Plain Markdown at `.claude/skill-addenda/csharp-backend-dev.md`, written for one project. It names what the agent
cannot guess:

```markdown
# Addendum My Project — csharp-backend-dev

Completes the global agent `csharp-backend-dev`: this file names My Project's paths and rules, and wins over the
global text wherever the two differ.

## Stack
ASP.NET Core 10, Minimal API, martinothamar/Mediator (not MediatR), EF Core + Npgsql, FluentValidation.

## The slice to copy
`src/MyProject.Api/Features/Billing/Invoices/` (`CreateInvoice/`, `InvoicesEndpoints.cs`, `IInvoiceRepository`).

## Database
Two contexts, `BillingDbContext` and `CatalogDbContext`; the `auth.*` tables belong to the auth service.
`dotnet ef migrations add <Name> --project src/MyProject.Api --context <Context>`.

## Errors
Codes are constants of the `*Codes` classes, listed in `testdata/error-codes.json`.

## Checks
dotnet build MyProject.slnx
dotnet test tests/MyProject.Api.Tests
dotnet test tests/MyProject.Api.IntegrationTests   # needs Docker
```

### Dispatching it

From a plan executed with `subagent-driven-development`, the controller gives each backend task to a fresh
`csharp-backend-dev` with the task's brief, the report file and the constraints file. Directly:

> Use the `csharp-backend-dev` agent to add the slice `CancelInvoice` under `Features/Billing/Invoices/`, with its
> unit tests and an integration test of the repository.

## `frontend-dev`

A frontend implementer for Next.js (App Router) / React / TypeScript projects: pages, components, Server Actions
(session checked first, input parsed server-side, honeypot on public forms), validation, translations and tests.
For a page, a component, a schema, a chart, an e-mail or a Prisma change it follows the matching build skill of this
repository and that skill's addendum. Its own addendum is `.claude/skill-addenda/frontend-dev.md`.

## Adding an agent

A file `<name>.md` in this folder, with a frontmatter `name` and `description` (the description says when to
dispatch it). It begins with the addendum step, names no project, and carries the context-budget rule. Run
`./setup` to link it, and add it to the table above and to the repository's `README.md`.
