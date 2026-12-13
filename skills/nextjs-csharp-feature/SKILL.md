---
name: nextjs-csharp-feature
description: Use when building a full-stack feature in a project whose frontend is Next.js (App Router) and whose backend is a C# / ASP.NET Core API built as vertical slices — a screen that reads or writes through a Server Action calling the backend. Covers the contract first, the backend slice, the Server Action and its server-side backend client, the component, the translations, the tests and checks of both sides, and the order in which csharp-backend-dev and frontend-dev are dispatched.
---

# Full-stack feature: Next.js + C# backend

A feature crosses three boundaries: the browser calls a Server Action, the action calls the C# API with a token it
mints on the server, the API runs a slice. Each side is built by its own skill; this one fixes the contract and the
order.

## Before anything

Read `.claude/skill-addenda/nextjs-csharp-feature.md` at the root of the project if it exists: it names the
project's backend client, session helper, failure keys, action runner, translation namespaces, guards and checks,
and wins over this skill wherever the two differ. Without one, take them from the project's `CLAUDE.md`. Where
neither says, follow this skill.

## 1. The contract, first

Write down, before any code, what both sides will hold to:

- the route and its method (`POST /api/invoices`), and the route group it belongs to (user, admin, public);
- the request body and the DTO returned, field by field with their types (a C# `decimal` is a JSON number, a
  `DateOnly` a `"YYYY-MM-DD"` string, an enum a string when the API serialises enums by name);
- every status the route answers, and for each refusal its business code;
- which codes the frontend shows on a field, which as the form's message, which it treats as a generic failure.

The backend implements the contract first; the frontend builds on what the backend delivered, never on a guess.

## 2. The backend slice

Follow `csharp-endpoint` and its addendum: request with the caller's id set by the endpoint, shape validator,
handler with an outcome per expected case, repository behind an interface, route mapped in the right group, codes
declared and listed, and the unit, integration and route tests.

## 3. Types on the frontend

- The DTO and the request's shape go where the project keeps shared interfaces; unions and const objects where it
  keeps types. A component's props interface stays in its file.
- With Zod, follow `new-validation`: the schema parses the form on the client and again in the action, and its
  messages are translation keys.

## 4. The Server Action

```ts
'use server';

/**
 * Creates an invoice for the signed-in user.
 * @param input - The form's values.
 * @returns The action's state: the created invoice, or a translation key.
 * @throws Never: every failure is returned in the state.
 */
export async function createInvoice(input: InvoiceInput): Promise<InvoiceState> {
  const session = await getSession();
  if (!session) return { success: false, error: ERR.SESSION_ENDED };

  const parsed = invoiceSchema.safeParse(input);
  if (!parsed.success) return { success: false, error: parsed.error.issues[0].message };

  try {
    const invoice = await backend<InvoiceDto>('/api/invoices', { method: 'POST', body: JSON.stringify(parsed.data) });
    return { success: true, data: invoice };
  } catch (error) {
    return { success: false, error: failureKey(error, ERR.CREATE_FAILED) };
  }
}
```

- The session is checked before anything else; the input is parsed on the server even when the client did.
- The backend is reached **only** through the project's server-side client, which mints or forwards the backend
  token: never a raw `fetch` with an `Authorization` header written by hand, never a token sent to the browser.
- A business code from the API becomes a translation key in one place (a map of codes to keys); a timeout and an
  ended session have their own keys, and a write that may have been saved says so.
- A read keeps its own failure and does not use the write's failure path.
- `'use server'` only in the actions folder: every export of such a module is a public endpoint. A helper the action
  calls imports `server-only`.

## 5. The component

Follow `new-component` and its addendum. A client component calls the action through the project's runner (the
hook that holds `isPending` and the error and turns a thrown call into a key), never with a bare `await` in an
event handler; the submit button is inert while pending; a failure that names no field is shown in the form's
alert, a field's failure under its field. A page follows `new-page`.

## 6. Translations

Every visible text is a key, added to every locale file under the namespace of the feature's area, with the same
keys in each locale.

## 7. Order of work and agents

1. Backend: the slice and its tests, committed, the contract delivered.
2. Frontend: types, schema, action, component, translations, tests.

With subagents (`subagent-driven-development`): one `csharp-backend-dev` for the backend task, then one
`frontend-dev` for the frontend task, **never both at once**; the frontend brief carries the contract as the backend
delivered it (route, DTO, codes). Each hands back around 100 tool calls with a state note; a fix round is a fresh
agent.

## 8. Checks

Both sides, with their real output (the addendum names the commands):

```bash
dotnet build && dotnet test          # backend: each test project with its counts
pnpm lint && pnpm typecheck && pnpm test   # frontend
```

Then `review-checklist` before the merge.
