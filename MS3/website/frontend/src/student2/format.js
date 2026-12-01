// Formatting helpers shared by the Student 2 pages.

export const pretty = (key) =>
  key
    .replace(/_/g, ' ')
    .replace(/\bid\b/i, 'ID')
    .replace(/^./, (c) => c.toUpperCase());

const isEmpty = (v) => v === null || v === undefined || v === '';

export const money = (v) =>
  isEmpty(v) ? '—' : `${Number(v).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })} EGP`;

export const num = (v, digits = 0) =>
  isEmpty(v) ? '—' : Number(v).toLocaleString('en-US', { maximumFractionDigits: digits });

export const minutes = (v) => (isEmpty(v) ? '—' : `${num(v, 1)} min`);

export const stars = (v) => (isEmpty(v) ? 'No ratings' : `${num(v, 2)} ★`);

// SQL DATE values arrive as midnight UTC; show them without shifting the day.
export function date(v) {
  if (isEmpty(v)) return '—';
  const d = new Date(v);
  return isNaN(d) ? String(v) : d.toLocaleDateString('en-GB', { timeZone: 'UTC', day: 'numeric', month: 'short', year: 'numeric' });
}

// Voucher discount: is_percentage + amount
export const discountText = (row) =>
  row.is_percentage === true || row.is_percentage === 1 ? `${num(row.amount, 2)}% off` : `${money(row.amount)} off`;

// Fallback for tables without explicit columns.
export function formatValue(key, value) {
  if (isEmpty(value)) return '—';
  if (typeof value === 'boolean') return value ? 'Yes' : 'No';
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}T/.test(value)) return date(value);
  if (typeof value === 'number') {
    if (/fee|amount|price|revenue|total|commission|sales/i.test(key)) return money(value);
    return num(value, 2);
  }
  return String(value);
}

const pad = (n) => String(n).padStart(2, '0');
const local = (d) => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
export const today = () => local(new Date());
export const daysAgo = (n) => local(new Date(Date.now() - n * 864e5));
