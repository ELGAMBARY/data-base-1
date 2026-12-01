// 3.3b View all zones with their delivery fees; create a zone and change a
// zone's fee (Super Admin only — hidden for Zone Admins).
// Uses: Create_Zone (4.4.f), Update_Zone_Fee (4.4.g), helper h_ZoneList

import { useState } from 'react';
import { api, useLoad, useMe } from '../api';
import { Button, Card, DataTable, Field, PageShell, ResultAlert, inputClass } from '../components/ui';
import { money } from '../format';

export default function ZonesPage() {
  const me = useMe();
  const zones = useLoad('/zones');
  const [result, setResult] = useState(null);
  const [newZone, setNewZone] = useState({ zone_name: '', delivery_fee: '' });
  const [editing, setEditing] = useState(null); // { id, fee }

  const validFee = (v) => v !== '' && Number(v) >= 0;

  async function create(e) {
    e.preventDefault();
    if (!newZone.zone_name.trim()) return setResult({ ok: false, message: 'Enter the name of the zone.' });
    if (!validFee(newZone.delivery_fee)) return setResult({ ok: false, message: 'The delivery fee must be a number, 0 or more.' });
    const r = await api('/zones', { method: 'POST', body: newZone });
    setResult(r);
    if (r.ok) { setNewZone({ zone_name: '', delivery_fee: '' }); zones.reload(); }
  }

  async function saveFee() {
    if (!validFee(editing.fee)) return setResult({ ok: false, message: 'The delivery fee must be a number, 0 or more.' });
    const r = await api(`/zones/${editing.id}/fee`, { method: 'PATCH', body: { delivery_fee: editing.fee } });
    setResult(r);
    if (r.ok) { setEditing(null); zones.reload(); }
  }

  return (
    <PageShell title="Zones" question="Where we deliver, and what each delivery costs the customer.">
      <ResultAlert result={result} onClose={() => setResult(null)} />

      {me.isSuper && (
        <Card title="Create a zone">
          <form onSubmit={create} className="flex flex-wrap items-end gap-4">
            <Field label="Zone name">
              <input className={inputClass} maxLength={50} value={newZone.zone_name}
                onChange={(e) => setNewZone({ ...newZone, zone_name: e.target.value })} />
            </Field>
            <Field label="Delivery fee (EGP)">
              <input type="number" min="0" step="0.01" className={inputClass} value={newZone.delivery_fee}
                onChange={(e) => setNewZone({ ...newZone, delivery_fee: e.target.value })} />
            </Field>
            <Button type="submit">Create zone</Button>
          </form>
        </Card>
      )}

      <Card title="All zones">
        <DataTable
          rows={zones.data?.rows}
          emptyText="There are no zones yet."
          columns={[
            { key: 'zone_name', label: 'Zone' },
            { key: 'delivery_fee', label: 'Delivery fee', render: (z) => money(z.delivery_fee), numeric: true },
          ]}
          actions={me.isSuper ? (z) => {
            if (editing?.id !== z.zone_id) {
              return <Button variant="ghost" onClick={() => setEditing({ id: z.zone_id, fee: String(z.delivery_fee) })}>Change fee</Button>;
            }
            return (
              <div className="flex items-center justify-end gap-2">
                <input type="number" min="0" step="0.01" autoFocus aria-label={`New fee for ${z.zone_name}`}
                  className={`${inputClass} w-32`} value={editing.fee}
                  onChange={(e) => setEditing({ id: z.zone_id, fee: e.target.value })} />
                <Button onClick={saveFee}>Save</Button>
                <Button variant="ghost" onClick={() => setEditing(null)}>Cancel</Button>
              </div>
            );
          } : undefined}
        />
      </Card>
    </PageShell>
  );
}
