---
name: new-page
description: Use when adding a page or a route to a Next.js App Router project (a showcase site, a SaaS, an admin area). Covers where the page goes (public, protected, API route), the central route table, the tab title and SEO metadata, the not-found page of a detail route, translations, the Server Action of a form, and the checks.
---

# New Page

A page touches more than its own file: the route table, the metadata, often the translations and a guard. Missing
one leaves a hard-coded URL, a tab without a title, a missing translation or a page anyone can open.

## 0. The project's addendum

Read `.claude/skill-addenda/new-page.md` at the root of the project if it exists: it names the project's paths,
helpers, guards and tests, and wins over this skill wherever the two differ. Without one, take them from the
project's `CLAUDE.md`. Where neither says, follow this skill.

## 1. Decide what kind of route it is

- **Public page** (landing, pricing, legal, sign-in): under the public tree or route group of the project.
- **Protected page** (dashboard, account, admin): under the tree the proxy (`proxy.ts`, formerly `middleware.ts`)
  protects. A protected page outside that tree means extending the proxy's `matcher`.
  A layout does not guard the page rendered beside it: Next renders both in parallel. A page restricted to a role
  checks the session itself, at its first line, before it reads anything.
- **API route**: `app/api/<resource>/route.ts`, exporting `GET`, `POST`… It checks the session and validates its
  input like a Server Action.

## 2. Register the route

Add the path to the project's central route table (one key per page; with next-intl, one entry per locale path).
No component writes a URL by hand: every link and redirect reads the table. A navigation menu that lists the page
reads it from the same table.

## 3. Write the page

```tsx
import type { Metadata } from 'next';

/**
 * Metadata of the page: its tab title, completed by the layout's title template.
 * @returns The page's metadata.
 * @throws Never.
 */
export function generateMetadata(): Metadata {
  return {
    title: 'Short title',
    description: 'What the page offers, 120 to 160 characters.',
    alternates: { canonical: '/the-path' },
  };
}

/**
 * The page.
 * @returns The page's content.
 * @throws Never.
 */
export default function ThePage() {
  return <main>{/* content */}</main>;
}
```

- **Every page has a tab title** (WCAG 2.4.2), except a landing page that keeps the brand alone. The root layout's
  `title.template` completes it (« Pricing — Brand »). A static `metadata` export is fine for a page in one language;
  a translated title goes through `generateMetadata`.
- A client page (`'use client'`) cannot export metadata: its title goes in a `layout.tsx` of the same folder.
- An indexable public page declares its `description` and its canonical address (absolute when the project has no
  `metadataBase`; with locales, one `hreflang` alternate per locale and `x-default`).
- A named default export function, never `React.FC`; JSDoc on every function.
- Reading cookies, headers, the session or `searchParams` turns the route dynamic. A page that must stay static reads
  none of them (with next-intl: `setRequestLocale(locale)` first, then `getTranslations({ locale, namespace })`).

## 4. A detail page (`[id]`)

- A record that does not exist raises `notFound()`, and the route has its own `not-found.tsx` beside the page whose
  heading names what is missing (« Account not found »), with that heading as its tab title.
- Only a real « not found » from the data source (a 404 from the API, no row) is a missing record. Every other
  failure reaches the error page: never `catch { notFound(); }`.
- A parameter refused without any read (an invalid date) can raise `notFound()` at once.

## 5. Translations (a project with locales)

Add the page's keys to every locale file at once, with the same structure; the localized path goes in the route
table. No visible text is written in the component.

## 6. A form on the page

- The Server Action lives in a `'use server'` module of the project's actions folder, and nowhere else: that
  directive turns every export into an endpoint any browser can call.
- It checks the session before anything else (a protected page), validates its input with the Zod schema the form
  uses, and returns a typed state the form renders (`useActionState`).
- A public form (sign-up, contact, newsletter) carries the project's honeypot field, checked server-side before
  any processing.

## 7. Check

```bash
pnpm lint
pnpm typecheck   # or: pnpm tsc --noEmit
pnpm test        # the guard tests the addendum names, at least
```

Then open the page in both themes and, with locales, in each language.
