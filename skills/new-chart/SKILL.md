---
name: new-chart
description: Use when creating a Recharts chart component in a React / Next.js project (a dashboard, a stats page). Covers the reusable chart before a new one, ResponsiveContainer, data types, theme colours in light and dark, numbers, chart types, memoization and testing under jsdom.
---

# New Chart

A chart is a client component drawn by Recharts inside a `ResponsiveContainer`, coloured by the theme's tokens.

## 0. The project's addendum

Read `.claude/skill-addenda/new-chart.md` at the root of the project if it exists: it names the charts folder, the
reusable chart components, the colour tokens and the test models, and wins over this skill wherever the two differ.
Without one, take them from the project's `CLAUDE.md`. Where neither says, follow this skill.

## 1. Before writing a new component

Look for a chart the project already has that takes a series and options: a curve over time is usually one more use
of it, not a new file. Recharts is installed once (`pnpm add recharts`, a version whose React peer matches the
project's); never `npm`.

## 2. Types and props

- The data point type goes to the project's types file when other files build the series; the props interface stays
  in the chart's file.

```ts
export type SeriesPoint = { date: string; value: number };
```

## 3. The component

```tsx
'use client';

import { Area, AreaChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts';
import type { SeriesPoint } from '@/lib/types';

interface ValueChartProps {
  data: SeriesPoint[];
  height?: number;
}

/**
 * The value over time, as a filled area.
 * @param props - The chart's props.
 * @param props.data - The series, oldest first.
 * @param props.height - The height in pixels (300 by default).
 * @returns The responsive chart.
 * @throws Never.
 */
export default function ValueChart({ data, height = 300 }: ValueChartProps) {
  return (
    <ResponsiveContainer width='100%' height={height}>
      <AreaChart data={data} margin={{ top: 4, right: 4, left: 0, bottom: 0 }}>
        <CartesianGrid strokeDasharray='3 3' stroke='var(--color-border)' />
        <XAxis dataKey='date' tick={{ fill: 'var(--color-muted-foreground)', fontSize: 12 }} />
        <YAxis tick={{ fill: 'var(--color-muted-foreground)', fontSize: 12 }} />
        <Tooltip contentStyle={{ backgroundColor: 'var(--color-surface)', border: '1px solid var(--color-border)' }} />
        <Area type='monotone' dataKey='value' stroke='var(--color-accent)' fill='var(--color-accent-bg)' strokeWidth={2} />
      </AreaChart>
    </ResponsiveContainer>
  );
}
```

- `'use client';` on the first line: Recharts runs in the browser only.
- `ResponsiveContainer width='100%'`, never a fixed width.
- Colours are CSS variables of the theme, never a hex value or a Tailwind palette name: the light and dark themes
  switch them alone. Gains and losses use the project's semantic tokens (profit / loss), never green and red literals.
- Numbers on axes and in the tooltip use the project's numeric font with `font-variant-numeric: tabular-nums`, and are
  formatted by the project's number helpers in the page's locale.
- `React.memo` (or `useMemo` on the derived series) when the series is large (over about 500 points) or the parent
  re-renders often.

| Need | Recharts |
|---|---|
| A value over time | `AreaChart` + `Area`, or `LineChart` + `Line` |
| Several series compared | `LineChart` + several `Line` |
| Quantities per period | `BarChart` + `Bar` |
| Two kinds combined (price and volume) | `ComposedChart` |
| Shares of a whole | `PieChart` + `Pie` |

## 4. Accessibility

A chart conveys its message in text too (a title, a summary, or the figures beside it). A decorative chart inside an
`aria-hidden` box leaves no focusable element inside it.

## 5. Testing under jsdom

`ResponsiveContainer` measures nothing in jsdom (size 0, nothing drawn). Two patterns:

- **Keep the real chart** (to read the SVG, the tab order): stub `ResizeObserver`
  (`vi.stubGlobal('ResizeObserver', class { observe() {} unobserve() {} disconnect() {} })`) and
  `vi.mock('recharts', …)` keeping the original module (`importOriginal`) but replacing `ResponsiveContainer` with a
  fixed-size `<div>` that passes `width` and `height` to its child.
- **Check the data passed**: `vi.mock('recharts', …)` replacing the components with `<div>`s that carry their data
  (`data-points`).

## 6. Check

```bash
pnpm lint
pnpm typecheck
```
