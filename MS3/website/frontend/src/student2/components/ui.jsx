// Shared building blocks for Student 2's pages (Tailwind).

import { useState } from 'react';
import { pretty, formatValue } from '../format';

export function PageShell({ title, question, children }) {
  return (
    <div className="mx-auto max-w-6xl px-4 py-8 space-y-6">
      <header>
        <h1 className="text-2xl font-semibold text-slate-900">{title}</h1>
        {question && <p className="mt-1 text-slate-500">{question}</p>}
      </header>
      {children}
    </div>
  );
}

export function Card({ title, actions, children }) {
  return (
    <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
      {(title || actions) && (
        <div className="mb-4 flex items-center justify-between gap-4">
          {title && <h2 className="text-lg font-medium text-slate-800">{title}</h2>}
          {actions}
        </div>
      )}
      {children}
    </section>
  );
}

const ALERT_STYLES = {
  success: 'border-emerald-200 bg-emerald-50 text-emerald-800',
  error: 'border-rose-200 bg-rose-50 text-rose-800',
  warning: 'border-amber-300 bg-amber-50 text-amber-900',
  info: 'border-sky-200 bg-sky-50 text-sky-800',
};

export function Alert({ type = 'info', children, onClose }) {
  if (!children) return null;
  return (
    <div role="alert" className={`flex items-start justify-between gap-4 rounded-xl border px-4 py-3 text-sm ${ALERT_STYLES[type]}`}>
      <div>{children}</div>
      {onClose && (
        <button onClick={onClose} className="opacity-60 hover:opacity-100" aria-label="Close">✕</button>
      )}
    </div>
  );
}

// Shows the result of an action: { ok, message } from the API.
export function ResultAlert({ result, onClose }) {
  if (!result) return null;
  return <Alert type={result.ok ? 'success' : 'error'} onClose={onClose}>{result.message}</Alert>;
}

export function DataTable({ rows, columns, hide = [], emptyText = 'Nothing to show.', rowClass, actions }) {
  if (!rows) return <p className="text-sm text-slate-400">Loading…</p>;
  if (!rows.length) return <p className="text-sm text-slate-500">{emptyText}</p>;
  // columns: [{ key, label, render?(row), numeric? }] — or every column of the first row.
  const cols = columns || Object.keys(rows[0]).filter((c) => !hide.includes(c)).map((key) => ({ key, label: pretty(key) }));
  const numeric = (c, r) => c.numeric ?? typeof r[c.key] === 'number';
  return (
    <div className="overflow-x-auto rounded-xl border border-slate-200">
      <table className="min-w-full divide-y divide-slate-200 text-sm">
        <thead className="bg-slate-50">
          <tr>
            {cols.map((c) => (
              <th key={c.key} className={`px-3 py-2 font-medium text-slate-600 whitespace-nowrap ${numeric(c, rows[0]) ? 'text-right' : 'text-left'}`}>
                {c.label}
              </th>
            ))}
            {actions && <th className="px-3 py-2" />}
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 bg-white">
          {rows.map((r, i) => (
            <tr key={i} className={rowClass ? rowClass(r, i) : 'hover:bg-slate-50'}>
              {cols.map((c) => (
                <td key={c.key} className={`px-3 py-2 text-slate-700 whitespace-nowrap ${numeric(c, r) ? 'text-right tabular-nums' : ''}`}>
                  {c.render ? c.render(r) : formatValue(c.key, r[c.key])}
                </td>
              ))}
              {actions && <td className="px-3 py-2 text-right">{actions(r)}</td>}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export function Field({ label, hint, children }) {
  return (
    <label className="block text-sm">
      <span className="mb-1 block font-medium text-slate-700">{label}</span>
      {children}
      {hint && <span className="mt-1 block text-xs text-slate-500">{hint}</span>}
    </label>
  );
}

export const inputClass =
  'w-full rounded-lg border border-slate-300 px-3 py-2 text-slate-900 focus:border-pink-500 focus:outline-none focus:ring-2 focus:ring-pink-200';

export function Button({ variant = 'primary', className = '', ...props }) {
  const styles = {
    primary: 'bg-pink-600 text-white hover:bg-pink-700',
    danger: 'bg-rose-600 text-white hover:bg-rose-700',
    ghost: 'bg-white text-slate-700 border border-slate-300 hover:bg-slate-50',
  };
  return (
    <button
      {...props}
      className={`rounded-lg px-4 py-2 text-sm font-medium transition disabled:cursor-not-allowed disabled:opacity-50 ${styles[variant]} ${className}`}
    />
  );
}

// "Are you sure?" dialog for actions that cannot be undone (3.1f).
export function ConfirmDialog({ open, title, children, confirmLabel = 'Confirm', danger, onConfirm, onCancel }) {
  const [busy, setBusy] = useState(false);
  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/40 p-4">
      <div className="w-full max-w-md rounded-2xl bg-white p-6 shadow-xl">
        <h3 className="text-lg font-semibold text-slate-900">{title}</h3>
        <div className="mt-2 text-sm text-slate-600">{children}</div>
        <div className="mt-6 flex justify-end gap-3">
          <Button variant="ghost" onClick={onCancel} disabled={busy}>Cancel</Button>
          <Button
            variant={danger ? 'danger' : 'primary'}
            disabled={busy}
            onClick={async () => { setBusy(true); await onConfirm(); setBusy(false); }}
          >
            {busy ? 'Working…' : confirmLabel}
          </Button>
        </div>
      </div>
    </div>
  );
}

export function DateRange({ from, to, onChange, onSubmit, busy }) {
  return (
    <form
      className="flex flex-wrap items-end gap-3"
      onSubmit={(e) => { e.preventDefault(); onSubmit(); }}
    >
      <Field label="From">
        <input type="date" className={inputClass} value={from} required onChange={(e) => onChange({ from: e.target.value, to })} />
      </Field>
      <Field label="To">
        <input type="date" className={inputClass} value={to} required min={from} onChange={(e) => onChange({ from, to: e.target.value })} />
      </Field>
      <Button type="submit" disabled={busy}>{busy ? 'Loading…' : 'Show'}</Button>
    </form>
  );
}

export function StatTile({ label, value, tone = 'default' }) {
  const tones = {
    default: 'text-slate-900',
    good: 'text-emerald-600',
    bad: 'text-rose-600',
  };
  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-4 shadow-sm">
      <div className="text-xs font-medium uppercase tracking-wide text-slate-500">{label}</div>
      <div className={`mt-1 text-2xl font-semibold ${tones[tone]}`}>{value}</div>
    </div>
  );
}

// Colored status badge (3.1: make status obvious at a glance).
// Teammates: <Badge value={order.status} /> for any status, type or role.
const BADGE_TONES = {
  green: 'bg-emerald-50 text-emerald-700 ring-emerald-600/20',
  amber: 'bg-amber-50 text-amber-800 ring-amber-600/25',
  red: 'bg-rose-50 text-rose-700 ring-rose-600/20',
  blue: 'bg-sky-50 text-sky-700 ring-sky-600/20',
  pink: 'bg-pink-50 text-pink-700 ring-pink-600/20',
  purple: 'bg-purple-50 text-purple-700 ring-purple-600/20',
  slate: 'bg-slate-100 text-slate-600 ring-slate-500/20',
};
const BADGE_MAP = {
  active: 'green', delivered: 'green', unused: 'green', available: 'green', 'super admin': 'pink',
  pending: 'amber', placed: 'amber', assigned: 'amber', 'in progress': 'blue', 'picked up': 'blue', 'zone admin': 'blue',
  suspended: 'red', rejected: 'red', cancelled: 'slate', blacklisted: 'red', expired: 'slate', used: 'slate',
  restaurant: 'pink', pharmacy: 'purple', unavailable: 'slate',
};
const BADGE_DOT = { green: 'bg-emerald-500', amber: 'bg-amber-500', red: 'bg-rose-500', blue: 'bg-sky-500', pink: 'bg-pink-500', purple: 'bg-purple-500', slate: 'bg-slate-400' };

export function Badge({ value, tone }) {
  if (value === null || value === undefined || value === '') return null;
  const t = tone || BADGE_MAP[String(value).toLowerCase()] || 'slate';
  return (
    <span className={`inline-flex items-center gap-1.5 whitespace-nowrap rounded-full px-2 py-0.5 text-xs font-medium ring-1 ring-inset ${BADGE_TONES[t]}`}>
      <span className={`h-1.5 w-1.5 rounded-full ${BADGE_DOT[t]}`} />
      {value}
    </span>
  );
}
