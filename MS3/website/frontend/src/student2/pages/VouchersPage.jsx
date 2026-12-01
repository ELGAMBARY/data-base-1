// 3.2e Issue a voucher to a customer and view all active vouchers.
// Uses: Issue_Voucher (4.4.i), ActiveVouchers (4.2.d), helper h_CustomerList

import { useState } from 'react';
import { api, useLoad } from '../api';
import { Badge, Button, Card, DataTable, Field, PageShell, ResultAlert, inputClass } from '../components/ui';
import { date, discountText, money, today } from '../format';

const EMPTY = { customer_id: '', promo_code: '', is_percentage: true, amount: '', expiry_date: '' };

export default function VouchersPage() {
  const customers = useLoad('/customers');
  const vouchers = useLoad('/vouchers/active');
  const [form, setForm] = useState(EMPTY);
  const [result, setResult] = useState(null);
  const [busy, setBusy] = useState(false);

  const set = (k) => (e) => setForm({ ...form, [k]: e.target.value });
  // Blacklisted customers cannot get vouchers (Issue_Voucher returns -3), so they are not offered.
  const eligible = (customers.data?.rows || []).filter((c) => c.account_status !== 'Blacklisted');

  // Check the input before calling the database (3.1e).
  function check() {
    if (!form.customer_id) return 'Choose the customer who gets the voucher.';
    if (!/^[A-Za-z0-9]{3,30}$/.test(form.promo_code)) return 'The promo code must be 3 to 30 letters or digits, with no spaces.';
    const a = Number(form.amount);
    if (!(a > 0)) return 'The discount must be a number greater than 0.';
    if (form.is_percentage && (a < 1 || a > 100)) return 'A percentage discount must be between 1 and 100.';
    if (!form.expiry_date || form.expiry_date < today()) return 'The expiry date cannot be in the past.';
    return null;
  }

  async function submit(e) {
    e.preventDefault();
    const problem = check();
    if (problem) return setResult({ ok: false, message: problem });
    setBusy(true);
    const r = await api('/vouchers', { method: 'POST', body: form });
    setBusy(false);
    setResult(r);
    if (r.ok) { setForm(EMPTY); vouchers.reload(); }
  }

  const preview = form.amount
    ? form.is_percentage ? `${form.amount}% off the order subtotal` : `${money(form.amount)} off the order subtotal`
    : undefined;

  return (
    <PageShell title="Vouchers" question="Reward a customer with a promo code, and see which vouchers can still be used.">
      <ResultAlert result={result} onClose={() => setResult(null)} />

      <Card title="Issue a voucher">
        <form onSubmit={submit} className="grid gap-4 md:grid-cols-2">
          <Field label="Customer">
            <select className={inputClass} value={form.customer_id} onChange={set('customer_id')}>
              <option value="">Choose a customer…</option>
              {eligible.map((c) => (
                <option key={c.customer_id} value={c.customer_id}>
                  {c.customer_name} ({c.username}){c.active_zone ? ` · ${c.active_zone}` : ''}
                </option>
              ))}
            </select>
          </Field>

          <Field label="Promo code" hint="3–30 letters or digits, for example SUMMER10">
            <input className={`${inputClass} uppercase`} value={form.promo_code} onChange={set('promo_code')} maxLength={30} />
          </Field>

          <Field label="Discount type">
            <div className="flex gap-2">
              {[{ v: true, label: 'Percentage (%)' }, { v: false, label: 'Fixed amount (EGP)' }].map((o) => (
                <button key={String(o.v)} type="button" onClick={() => setForm({ ...form, is_percentage: o.v })}
                  className={`flex-1 rounded-lg border px-3 py-2 text-sm ${form.is_percentage === o.v
                    ? 'border-pink-500 bg-pink-50 text-pink-700' : 'border-slate-300 text-slate-600 hover:bg-slate-50'}`}>
                  {o.label}
                </button>
              ))}
            </div>
          </Field>

          <Field label={form.is_percentage ? 'Discount (%)' : 'Discount (EGP)'} hint={preview}>
            <input type="number" min={form.is_percentage ? 1 : 0.01} max={form.is_percentage ? 100 : undefined} step="0.01"
              className={inputClass} value={form.amount} onChange={set('amount')} />
          </Field>

          <Field label="Expires on">
            <input type="date" min={today()} className={inputClass} value={form.expiry_date} onChange={set('expiry_date')} />
          </Field>

          <div className="flex items-end">
            <Button type="submit" disabled={busy}>{busy ? 'Issuing…' : 'Issue voucher'}</Button>
          </div>
        </form>
      </Card>

      <Card title={`Active vouchers${vouchers.data ? ` (${vouchers.data.rows.length})` : ''}`}>
        <DataTable
          rows={vouchers.data?.rows}
          emptyText="There are no active vouchers."
          columns={[
            { key: 'promo_code', label: 'Code', render: (r) => <span className="font-mono font-medium">{r.promo_code}</span> },
            { key: 'customer_name', label: 'Customer' },
            { key: 'discount', label: 'Discount', render: discountText },
            { key: 'type', label: 'Type', render: (r) => <Badge value={r.is_percentage ? 'Percentage' : 'Fixed'} tone={r.is_percentage ? 'pink' : 'blue'} /> },
            { key: 'status', label: 'Status', render: () => <Badge value="Unused" /> },
            { key: 'expiry_date', label: 'Expires', render: (r) => date(r.expiry_date) },
          ]}
        />
      </Card>
    </PageShell>
  );
}
