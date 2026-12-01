// 3.3d Revenue of a day.
// Question: where did the money of this day come from, and how much did the platform earn?
// Uses: Daily_Revenue_Report (4.4.n)

import { useState } from 'react';
import { Alert, Badge, Button, Card, DataTable, Field, PageShell, StatTile, inputClass } from '../components/ui';
import { Donut } from '../components/charts';
import { date as fmtDate, money, num, today } from '../format';
import { useReport } from './reportUtils';

export default function DailyRevenuePage() {
  const [day, setDay] = useState(today());
  const report = useReport('/reports/revenue');
  const rows = report.data?.rows || [];
  const t = report.data?.totals;

  // Biggest source of money that day
  const top = rows.length ? [...rows].sort((a, b) => Number(b.gross_sales) - Number(a.gross_sales))[0] : null;

  return (
    <PageShell title="Revenue of a day" question="Where did the money of this day come from, and how much did the platform earn?">
      <Card>
        <form className="flex items-end gap-3" onSubmit={(e) => { e.preventDefault(); report.run({ date: day }); }}>
          <Field label="Day">
            <input type="date" max={today()} required className={inputClass} value={day} onChange={(e) => setDay(e.target.value)} />
          </Field>
          <Button type="submit" disabled={report.busy}>{report.busy ? 'Loading…' : 'Show'}</Button>
        </form>
      </Card>

      {report.error && <Alert type="error">{report.error}</Alert>}

      {report.data && rows.length === 0 && (
        <Alert type="info">There were no orders on {fmtDate(day)}. Choose another day.</Alert>
      )}

      {rows.length > 0 && (
        <>
          <div className="grid grid-cols-2 gap-3 md:grid-cols-4">
            <StatTile label="Platform earned (10%)" value={money(t.platform_commission)} tone="good" />
            <StatTile label="Gross sales" value={money(t.gross_sales)} />
            <StatTile label="Delivery fees" value={money(t.delivery_fees)} />
            <StatTile label="Order parts" value={num(t.number_of_suborders)} />
          </div>
          {top && (
            <p className="text-sm text-slate-600">
              Most of the money came from <strong>{top.business_type.toLowerCase()}s in {top.zone_name}</strong>{' '}
              ({money(top.gross_sales)} of sales).
            </p>
          )}
          <Card title="Where the money came from">
            <Donut
              format={money}
              centerValue={money(t.gross_sales)}
              centerLabel="gross sales"
              data={rows.map((r) => ({ label: `${r.zone_name} · ${r.business_type}`, value: r.gross_sales }))}
            />
          </Card>
          <Card title="Breakdown">
            <DataTable
              rows={rows}
              columns={[
                { key: 'zone_name', label: 'Zone' },
                { key: 'business_type', label: 'Business type', render: (r) => <Badge value={r.business_type} /> },
                { key: 'number_of_suborders', label: 'Order parts', render: (r) => num(r.number_of_suborders), numeric: true },
                { key: 'gross_sales', label: 'Gross sales', render: (r) => money(r.gross_sales), numeric: true },
                { key: 'delivery_fees', label: 'Delivery fees', render: (r) => money(r.delivery_fees), numeric: true },
                { key: 'platform_commission', label: 'Platform commission', render: (r) => money(r.platform_commission), numeric: true },
              ]}
            />
          </Card>
        </>
      )}
    </PageShell>
  );
}
