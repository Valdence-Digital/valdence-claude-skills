---
name: new-component
description: Use when creating a standalone React component (a UI primitive, a layout block, a navigation element, a feature widget) in a Next.js / React project. Covers where it goes, the props interface, the export and JSDoc, client or server, classes, icons, overlays, accessibility and the checks.
---

# New Component

A standalone component creates no page and no full-stack feature. It follows the project's structure and code
conventions.

## 0. The project's addendum

Read `.claude/skill-addenda/new-component.md` at the root of the project if it exists: it names the component
folders, the libraries (icons, overlays, button) and the project's rules, and wins over this skill wherever the two
differ. Without one, take them from the project's `CLAUDE.md`. Where neither says, follow this skill.

## 1. Where it goes

- Reused by several routes → `src/components/<category>/` (`ui/` primitives, `layout/`, `navigation/`, a feature
  folder…). If no category fits, create one; never a component at the root of `components/`.
- Used by one route only, never imported elsewhere → colocated beside that route (`app/<route>/components/`).
- Before writing one, look for an existing component that does the job: a second button, card or dialog is a defect.

## 2. The component

```tsx
import clsx from 'clsx';

interface ComponentNameProps {
  /** What the prop is for. */
  label: string;
  active?: boolean;
}

/**
 * What the component shows and when to use it.
 * @param props - The component's props.
 * @param props.label - The visible label.
 * @param props.active - Whether it is shown as active.
 * @returns The component.
 * @throws Never.
 */
export default function ComponentName({ label, active = false }: ComponentNameProps) {
  return <div className={clsx('base-classes', { 'active-classes': active })}>{label}</div>;
}
```

- The props interface stays in the component's file, above it: it has no other consumer. An interface shared by
  several files goes to the project's shared interfaces file, a type or a const object to its types file.
- A named default export function, never `React.FC`; JSDoc with `@param`, `@returns`, `@throws`.
- `'use client';` on the first line, before the imports, only when the component uses state, effects, events or a
  browser API. A server component is the default.
- `clsx` for conditional classes, Tailwind for the rest; colours, radii and fonts from the design tokens
  (`DESIGN.md` or the theme file), never a literal value.
- One icon library (the project's, often Lucide React). Overlays (modal, sheet, menu) through the project's
  primitive (often Radix UI), never a hand-made `div`.
- With locales: no visible text in the component, every string through the translations.

## 3. Accessibility

- Every interactive control is a real control (`button`, `a`, the project's `Button`), with a visible focus ring
  (`focus-visible:`), never `outline-none` alone, and a pointer cursor.
- A control that keeps the focus while it is busy uses `aria-disabled` and a guard in its handler, not `disabled`
  (which drops the focus to `<body>`). A deletion or the end of an edit moves the focus somewhere meaningful.
- An icon-only button has an accessible name; a decorative icon is `aria-hidden`.
- A form control has its `<label>`; an error is tied to its field (`aria-describedby`).

## 4. Check

```bash
pnpm lint
pnpm typecheck
```

A component with logic of its own (state, a computed label, a keyboard behaviour) gets a Vitest + Testing Library
test beside the project's other component tests.
