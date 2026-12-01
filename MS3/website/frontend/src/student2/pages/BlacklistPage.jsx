// 3.2f Blacklist a customer with a reason, and lift a blacklist that I set.
// Uses: Blacklist_Customer (4.4.j), Lift_Customer_Blacklist (4.4.k),
//       helpers h_CustomerList, h_BlacklistedCustomers

import { useState } from 'react';
import { api, useLoad, useMe } from '../api';
import { Badge, Button, Card, ConfirmDialog, DataTable, Field, PageShell, ResultAlert, inputClass } from '../components/ui';

export default function BlacklistPage() {
  const me = useMe();
  const customers = useLoad('/customers');
  const blacklist = useLoad('/blacklist');
  const [form, setForm] = useState({ customer_id: '', reason: '' });
  const [result, setResult] = useState(null);
  const [confirm, setConfirm] = useState(null); // { kind: 'add' | 'lift', id, name }

  // A Zone Admin can only blacklist customers whose active address is in their zone
  // (Blacklist_Customer returns -3 otherwise), so only those are offered.
  const choices = (customers.data?.rows || []).filter(
    (c) => c.account_status !== 'Blacklisted' && (me.isSuper || !me.zone || c.active_zone === me.zone)
  );
  const chosen = choices.find((c) => String(c.customer_id) === String(form.customer_id));

  function askToBlacklist(e) {
    e.preventDefault();
    if (!form.customer_id) return setResult({ ok: false, message: 'Choose the customer to blacklist.' });
    if (form.reason.trim().length < 5) return setResult({ ok: false, message: 'Write the reason for the blacklist (at least 5 characters).' });
    setConfirm({ kind: 'add', id: form.customer_id, name: chosen?.customer_name });
  }

  async function doConfirmed() {
    const r = confirm.kind === 'add'
      ? await api('/blacklist', { method: 'POST', body: form })
      : await api(`/blacklist/${confirm.id}`, { method: 'DELETE' });
    setConfirm(null);
    setResult(r);
    if (r.ok) {
      setForm({ customer_id: '', reason: '' });
      blacklist.reload();
      customers.reload();
    }
  }

  return (
    <PageShell title="Blacklist" question="Stop a customer from ordering, and lift the blacklists you set.">
      <ResultAlert result={result} onClose={() => setResult(null)} />

      <Card title="Blacklist a customer">
        <form onSubmit={askToBlacklist} className="grid gap-4 md:grid-cols-2">
          <Field label="Customer" hint={!me.isSuper && me.zone ? `Customers whose active address is in ${me.zone}.` : undefined}>
            <select className={inputClass} value={form.customer_id} onChange={(e) => setForm({ ...form, customer_id: e.target.value })}>
              <option value="">Choose a customer…</option>
              {choices.map((c) => (
                <option key={c.customer_id} value={c.customer_id}>
                  {c.customer_name} ({c.username}){c.active_zone ? ` · ${c.active_zone}` : ''}
                </option>
              ))}
            </select>
          </Field>
          <Field label="Reason" hint="Other admins will see why.">
            <input className={inputClass} value={form.reason} maxLength={255}
              onChange={(e) => setForm({ ...form, reason: e.target.value })} />
          </Field>
          <div className="md:col-span-2">
            <Button type="submit" variant="danger">Blacklist…</Button>
          </div>
        </form>
      </Card>

      <Card title="Blacklisted customers">
        <DataTable
          rows={blacklist.data?.rows}
          emptyText="No customer is blacklisted."
          columns={[
            { key: 'customer_name', label: 'Customer' },
            { key: 'status', label: 'Status', render: () => <Badge value="Blacklisted" /> },
            { key: 'reason', label: 'Reason', render: (r) => <span className="whitespace-normal">{r.reason}</span> },
            { key: 'blacklisted_by', label: 'Blacklisted by', render: (r) => (r.can_lift ? 'You' : r.blacklisted_by) },
          ]}
          actions={(r) =>
            r.can_lift ? (
              <Button variant="ghost" onClick={() => setConfirm({ kind: 'lift', id: r.customer_id, name: r.customer_name })}>
                Lift
              </Button>
            ) : (
              <span className="text-xs text-slate-400">Only {r.blacklisted_by} can lift it</span>
            )
          }
        />
      </Card>

      <ConfirmDialog
        open={!!confirm}
        danger={confirm?.kind === 'add'}
        title={confirm?.kind === 'add' ? `Blacklist ${confirm?.name}?` : `Lift the blacklist on ${confirm?.name}?`}
        confirmLabel={confirm?.kind === 'add' ? 'Yes, blacklist' : 'Yes, lift it'}
        onCancel={() => setConfirm(null)}
        onConfirm={doConfirmed}
      >
        {confirm?.kind === 'add' ? (
          <ul className="list-disc space-y-1 pl-5">
            <li>They will not be able to create a cart, check out or reorder.</li>
            <li>Their orders that were not picked up yet are cancelled and refunded to their wallet.</li>
            <li>Their unused vouchers are deleted. This cannot be undone.</li>
            <li>Only you will be able to lift the blacklist.</li>
          </ul>
        ) : (
          'They will be able to order again straight away. Deleted vouchers do not come back.'
        )}
      </ConfirmDialog>
    </PageShell>
  );
}
