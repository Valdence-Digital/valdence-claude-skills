---
name: csharp-endpoint
description: Use when adding or changing an HTTP endpoint in a C# / ASP.NET Core backend built as vertical slices (Minimal API or controllers, a Mediator request and handler). Covers the slice folder, the request with the caller's id, shape validation, the handler and its outcome, business error codes as problem details, the repository and its interface, the route mapping, and the unit, integration and endpoint tests.
---

# C# Endpoint (Vertical Slice)

One use case of the API, delivered as one slice: from the route to the database, with its tests.

## Before anything

Read `.claude/skill-addenda/csharp-endpoint.md` at the root of the project if it exists: it names the project's
paths, its Mediator library, the slice to copy, where error codes are listed and the checks, and wins over this
skill wherever the two differ. Without one, take them from the project's `CLAUDE.md`. Where neither says, follow
this skill.

Then open the project's model slice of the same kind (a create, a read, an update, a delete) and copy its shape:
names, base types, how the endpoint maps an outcome. This skill shows the method; the project's slice shows the
code.

## 1. The slice folder

```
Features/<Group>/<Domain>/
  <Domain>Endpoints.cs     # the domain's routes; mapped from the project's endpoint root
  <Domain>Dto.cs           # what the API returns
  <Domain>Codes.cs         # the domain's business error codes (constants)
  <Domain>Mapping.cs       # entity → DTO, one place
  <Action>/
    <Action>Request.cs
    <Action>Validator.cs
    <Action>Handler.cs
    <Action>Outcome.cs     # with <Action>Result.cs when the outcome is an enum plus a payload
```

A new action in an existing domain adds one folder and one route; a new domain adds the folder and maps its routes
once from the endpoint root. Nothing goes into `Program.cs`: handlers and validators are found by the Mediator
source generator or assembly scanning.

## 2. The request

```csharp
/// <summary>Creates an invoice for the caller.</summary>
/// <param name="CustomerId">The customer billed.</param>
/// <param name="Amount">The amount, in the account's currency.</param>
/// <param name="UserId">The caller; set by the endpoint from the authenticated principal, never by the body.</param>
public sealed record CreateInvoiceRequest(Guid CustomerId, decimal Amount, string UserId = "")
    : IRequest<CreateInvoiceOutcome>;
```

- A `record` that implements the project's Mediator interface (`martinothamar/Mediator` and MediatR differ: use the
  one the project uses).
- The caller's id is a property the endpoint sets (`body with { UserId = … }`); a route id likewise. The body never
  decides who is acting.

## 3. The validator: shape only

```csharp
public sealed class CreateInvoiceValidator : AbstractValidator<CreateInvoiceRequest>
{
    public CreateInvoiceValidator()
    {
        RuleFor(r => r.Amount).GreaterThan(0).WithErrorCode(InvoiceCodes.AmountOutOfRange);
    }
}
```

Required, length, range, format: what can be judged from the request alone. Each rule carries a business code. A
rule that reads the database, crosses two fields with a business meaning, or depends on a record's state is
**semantic** and belongs to the handler.

## 4. The handler and its outcome

```csharp
public enum CreateInvoiceResult { Created, NotFound, CustomerArchived }

public sealed record CreateInvoiceOutcome(CreateInvoiceResult Result, InvoiceDto? Invoice);

public sealed class CreateInvoiceHandler(IInvoiceRepository invoices, ICustomerRepository customers, TimeProvider time)
    : IRequestHandler<CreateInvoiceRequest, CreateInvoiceOutcome>
{
    public async ValueTask<CreateInvoiceOutcome> Handle(CreateInvoiceRequest request, CancellationToken ct)
    {
        var customer = await customers.GetOwnedAsync(request.CustomerId, request.UserId, ct);
        if (customer is null) return new(CreateInvoiceResult.NotFound, null);
        if (customer.IsArchived) return new(CreateInvoiceResult.CustomerArchived, null);

        var invoice = Invoice.Create(request.UserId, customer.Id, request.Amount, time.GetUtcNow());
        var saved = await invoices.CreateAsync(invoice, ct);
        return new(CreateInvoiceResult.Created, InvoiceMapping.ToDto(saved));
    }
}
```

- `sealed`, primary constructor, dependencies on **interfaces** only (repositories, services, `TimeProvider`).
- Every expected case is a member of the outcome — not found, each refusal — never an exception.
- An id the caller supplied is read **scoped to the caller**: another user's record is "not found".
- Business rules that do not need I/O live in the domain (`Invoice.Create`, a calculator), where a unit test reaches
  them without substitutes.
- A handler never calls another handler.

## 5. The repository

The handler's interface (`I<Domain>Repository`) lives where the project keeps them, its implementation over the
`DbContext` beside it, registered once. Reads are `AsNoTracking()` and project to what the caller needs; a query
loading two collections states its split mode; a write over several rows runs in one transaction. A schema change
goes through a migration that you read before applying it.

## 6. The route

```csharp
routes.MapPost("/invoices", async (HttpContext ctx, ISender mediator, CreateInvoiceRequest body, CancellationToken ct) =>
    ToResult(await mediator.Send(body with { UserId = ctx.User.UserId() }, ct)));

public static IResult ToResult(CreateInvoiceOutcome outcome) => outcome.Result switch
{
    CreateInvoiceResult.Created => Results.Created($"/api/invoices/{outcome.Invoice!.Id}", outcome.Invoice),
    CreateInvoiceResult.NotFound => Results.NotFound(),
    CreateInvoiceResult.CustomerArchived => ApiResults.Failure(StatusCodes.Status409Conflict, InvoiceCodes.CustomerArchived),
    _ => throw new UnreachableException($"No HTTP answer for {outcome.Result}."),
};
```

- The endpoint builds the request, sends it, maps the outcome. It never calls a repository or a `DbContext`.
- One arm per outcome member; a missing arm throws instead of answering a wrong status.
- A refusal answers RFC 7807 problem details with its business code, through the project's helper; the code is
  declared once in `<Domain>Codes` and added wherever the project lists its codes.
- Authorization comes from the route group the route is mapped in (a policy, a role); check the group before
  mapping a route that needs another level.
- Document the route on its mapping method: each status it answers and the codes it can carry.

## 7. The tests (same commit)

| Kind | Where | What |
|---|---|---|
| Validator | unit project | each rule: a valid request passes, each invalid field fails with its code |
| Handler | unit project | the success, each refusal member, not found and another user's id; interfaces substituted |
| Domain | unit project | the pure rules the handler delegates to |
| Repository | integration project, real database | the query returns what the handler expects, scoped to the owner; constraints hold |
| Route | integration project, real host | status codes, problem details with the code, authorization (no token, wrong role) |

Write the failing test first (`test-driven-development`). An integration test that cannot reach its database is
skipped, not passed: report the counts.

## 8. Checks

The addendum names them; by default:

```bash
dotnet build            # no error, no new warning
dotnet test             # each test project, with its own count of passed, failed, skipped
```
