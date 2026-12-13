---
name: review-checklist
description: Use when reviewing the code of a Next.js / React / TypeScript project before a merge or after a feature: a checklist of what ESLint does not catch (types, JSDoc, routes, server-side checks of Server Actions, honeypot, accessibility, translations, secrets, design tokens, tests). Then hand over to requesting-code-review.
---

# Review Checklist

A checklist of what the linter does not catch, before the general review workflow.

## 0. The project's addendum

Read `.claude/skill-addenda/review-checklist.md` at the root of the project if it exists: it adds the project's own
checks (guard tests, back end, commands) and wins over this skill wherever the two differ. Without one, take the
conventions from the project's `CLAUDE.md`.

## TypeScript and React

- [ ] No `any`; a props interface stays in its component's file, a shared interface or type in the project's shared
      files
- [ ] JSDoc on every function: `@param`, `@returns`, `@throws`
- [ ] Named default export functions, never `React.FC`; `'use client'` only where state, effects or events need it
- [ ] No hard-coded URL: links and redirects read the route table (with next-intl, its navigation wrappers)
- [ ] No duplicate of an existing component, helper or schema

## Server side

- [ ] `'use server'` only in the actions folder: every export of such a module is an endpoint any browser can call;
      a helper imports `server-only` instead
- [ ] Every Server Action and route handler checks the session (and the role) **before** it reads or writes
      anything, and validates its input with the Zod schema, even when the client already did
- [ ] A public form (sign-up, contact, sign-in) carries the honeypot, checked server-side first
- [ ] No secret, token or session object in a client component's props, a log line or an error message
- [ ] A failure the user can act on is said, not swallowed; a read failure is not shown as « not found »

## Accessibility

- [ ] Every interactive control is a real control with a visible `focus-visible` ring and a pointer cursor
- [ ] A busy control uses `aria-disabled` and a guard, never `disabled` while it may hold the focus; a deletion or
      the end of an edit never leaves the focus on `<body>`
- [ ] A dialog has a title; an icon-only button has a name; a form field has its label and its error tied to it
- [ ] Every page has a tab title

## Translations and design

- [ ] With locales: every key in every locale file with the same structure; no visible text written in a component
- [ ] Colours, fonts, radii and motion from the design tokens (`DESIGN.md`), never literal values; numbers in the
      numeric font with tabular figures

## Tests and build

- [ ] A new behaviour has its test; a fixed bug has the test that would have caught it
- [ ] `pnpm lint` → 0 errors
- [ ] `pnpm typecheck` → 0 errors
- [ ] `pnpm test` → green

## After the checklist

Invoke `requesting-code-review` for the general review workflow before the merge.
