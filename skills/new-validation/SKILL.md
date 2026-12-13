---
name: new-validation
description: Use when adding a Zod validation schema to a TypeScript project (a form, a Server Action, an API route). Covers where schemas live, error messages as translation keys, reusing shared rules, the inferred type, and using one schema on the client and the server.
---

# New Validation

One schema validates a payload on both sides: the form gives instant feedback with it, and the Server Action or
route handler trusts nothing until it has parsed the input with it again.

## 0. The project's addendum

Read `.claude/skill-addenda/new-validation.md` at the root of the project if it exists: it names the validation
folders, the error-key files and the project's rules, and wins over this skill wherever the two differ. Without one,
take them from the project's `CLAUDE.md`. Where neither says, follow this skill.

## 1. The schema

In the project's validation folder, one subfolder or file per domain (`lib/validation/<domain>/`):

```ts
import { z } from 'zod';
import { emailSchema } from '@/lib/validation/shared';
import { ContactErrorKeys as ERR } from '@/lib/validation/contact/error-keys';

export const contactSchema = z.object({
  email: emailSchema,
  message: z.string().trim().min(1, ERR.MESSAGE_REQUIRED).max(2000, ERR.MESSAGE_TOO_LONG),
});
```

- A rule a shared schema already holds (an e-mail, a password, a name) is reused, never restated: two copies drift.
- Strings are trimmed before any length check; a length both layers enforce (front and back end, database column)
  comes from one constant.
- With locales, an error message is a **translation key**, never a readable sentence: the domain declares its keys
  in one file, the schema reads the constant, and the component calls `t(key)`. A new key goes to that file and to
  every locale file.
- Without locales, the messages still live in one place per domain, not inline in each schema.

## 2. The inferred type

Next to the schema, only when more than one file uses it:

```ts
export type ContactPayload = z.infer<typeof contactSchema>;
```

## 3. Using it

```ts
const result = contactSchema.safeParse(raw);
if (!result.success) {
  return { error: result.error.issues[0].message }; // a translation key
}
```

- The server always parses, even when the client already did.
- A form judges a submit on the values typed at that instant; a debounce only times the field messages.

## 4. Check

```bash
pnpm lint
pnpm typecheck
```

A schema with rules of its own gets a unit test of its edge cases (empty, too long, trimmed, the boundary values).
