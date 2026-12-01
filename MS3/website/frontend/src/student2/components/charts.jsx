// Small, dependency-free charts (plain SVG + Tailwind), so nobody needs to
// install a chart library. Values always appear as text too, not only as length.

import { num, stars } from '../format';

// Categorical palette (distinct in light mode, readable on white).
export const PALETTE = ['#ec4899', '#0ea5e9', '#22c55e', '#a855f7', '#eab308', '#f97316', '#14b8a6', '#64748b'];

/**
 * Horizontal bar chart.
 * data: [{ label, value, color?, note? }]
 * format: value -> text shown at the end of the bar
 */
export function BarChart({ data, format = (v) => v, max, color = '#ec4899', emptyText = 'No data to chart.' }) {
  if (!data || !data.length) return <p className="text-sm text-slate-500">{emptyText}</p>;
  const top = max ?? Math.max(...data.map((d) => Number(d.value) || 0), 0);
  return (
    <ul className="space-y-2.5" role="list">
      {data.map((d, i) => {
        const v = Number(d.value) || 0;
        const pct = top > 0 ? Math.max((v / top) * 100, v > 0 ? 2 : 0) : 0;
        return (
          <li key={i} className="grid grid-cols-[minmax(6rem,10rem)_1fr_auto] items-center gap-3 text-sm">
            <span className="truncate text-slate-700" title={d.label}>{d.label}</span>
            <span className="h-3 rounded-full bg-slate-100">
              <span
                className="block h-3 rounded-full transition-[width] duration-700 ease-out"
                style={{ width: `${pct}%`, backgroundColor: d.color || color }}
              />
            </span>
            <span className="min-w-[4.5rem] text-right font-medium tabular-nums text-slate-900">
              {format(d.value)}{d.note && <span className="ml-1 text-xs font-normal text-slate-400">{d.note}</span>}
            </span>
          </li>
        );
      })}
    </ul>
  );
}

/**
 * Donut chart with a legend.
 * data: [{ label, value }]; centerLabel/centerValue shown in the middle.
 */
export function Donut({ data, format = (v) => v, centerLabel, centerValue, size = 180 }) {
  const items = (data || []).filter((d) => Number(d.value) > 0);
  if (!items.length) return <p className="text-sm text-slate-500">No data to chart.</p>;
  const total = items.reduce((s, d) => s + Number(d.value), 0);
  const r = 70, c = 2 * Math.PI * r;
  let offset = 0;
  return (
    <div className="flex flex-wrap items-center gap-6">
      <svg width={size} height={size} viewBox="0 0 180 180" role="img" aria-label={centerLabel}>
        <g transform="rotate(-90 90 90)">
          <circle cx="90" cy="90" r={r} fill="none" stroke="#f1f5f9" strokeWidth="22" />
          {items.map((d, i) => {
            const len = (Number(d.value) / total) * c;
            const seg = (
              <circle key={i} cx="90" cy="90" r={r} fill="none" stroke={PALETTE[i % PALETTE.length]} strokeWidth="22"
                strokeDasharray={`${Math.max(len - 2, 0.5)} ${c}`} strokeDashoffset={-offset}>
                <title>{`${d.label}: ${format(d.value)}`}</title>
              </circle>
            );
            offset += len;
            return seg;
          })}
        </g>
        {centerValue && (
          <>
            <text x="90" y="86" textAnchor="middle" className="fill-slate-900" style={{ fontSize: 17, fontWeight: 700 }}>{centerValue}</text>
            <text x="90" y="106" textAnchor="middle" className="fill-slate-500" style={{ fontSize: 11 }}>{centerLabel}</text>
          </>
        )}
      </svg>
      <ul className="min-w-[12rem] flex-1 space-y-2 text-sm">
        {items.map((d, i) => (
          <li key={i} className="flex items-center gap-2">
            <span className="h-3 w-3 shrink-0 rounded-sm" style={{ backgroundColor: PALETTE[i % PALETTE.length] }} />
            <span className="flex-1 text-slate-700">{d.label}</span>
            <span className="font-medium tabular-nums text-slate-900">{format(d.value)}</span>
            <span className="w-12 text-right text-xs tabular-nums text-slate-400">{Math.round((Number(d.value) / total) * 100)}%</span>
          </li>
        ))}
      </ul>
    </div>
  );
}

// Five stars filled to the average, with the number beside them.
export function StarBar({ value }) {
  if (value == null) return <span className="text-slate-400">No ratings</span>;
  const pct = (Number(value) / 5) * 100;
  return (
    <span className="inline-flex items-center gap-2" title={`${stars(value)}`}>
      <span className="relative inline-block text-base leading-none tracking-tight">
        <span className="text-slate-200">★★★★★</span>
        <span className="absolute inset-0 overflow-hidden text-amber-400" style={{ width: `${pct}%` }}>★★★★★</span>
      </span>
      <span className="tabular-nums text-slate-700">{num(value, 2)}</span>
    </span>
  );
}
