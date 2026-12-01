// 3.3c Zone comparison.
// Question: which zone is strongest and which needs help? Compare the zones by
// businesses, orders, delivery speed and commission, for a date range I choose.
// Uses: BusinessesPerZone (4.2.b), ZoneDeliveryPerformance (4.2.h), ZoneOrderReport (4.4.l)
// The backend calls ZoneOrderReport once per zone and joins the three by zone_id.

import { useState } from 'react';
import { Alert, Badge, Card, DataTable, DateRange, PageShell, StatTile } from '../components/ui';
import { daysAgo, minutes, money, num, today } from '../format';
import { useReport } from './reportUtils';
import { BarChart } from '../components/charts';

// Strongest = most orders in the period, then most commission, then most businesses.
const score = (z) => [Number(z.orders), Number(z.platform_commission), Number(z.active_businesses)];
function compare(a, b) {
  const x = score(a), y = score(b);
  for (let i = 0; i < x.length; i++) if (x[i] !== y[i]) return y[i] - x[i];
  return 0;
}

export default function ZoneComparisonPage() {
  const [range, setRange] = useState({ from: daysAgo(30), to: today() });
  const report = useReport('/reports/zones');

  const rows = report.data ? [...report.data.rows].sort(compare) : null;
  const strongest = rows && rows.length > 1 ? rows[0] : null;
  const weakest = rows && rows.length > 1 ? rows[rows.length - 1] : null;
  const barColor = (r) => (r === strongest ? '#16a34a' : r === weakest ? '#e11d48' : '#ec4899');

  return (
    <PageShell title="Zone comparison" question="Which zone is strongest, and which needs help?">
      <Card>
        <DateRange {...range} busy={report.busy} onChange={setRange} onSubmit={() => report.run(range)} />
      </Card>

      {report.error && <Alert type="error">{report.error}</Alert>}
      {!report.data && !report.error && <p className="text-sm text-slate-500">Choose a period and press Show.</p>}

      {rows && (
        <>
          {strongest && (
            <>
              <div className="grid gap-3 md:grid-cols-2">
                <StatTile label="💪 Strongest zone" tone="good" value={strongest.zone_name} />
                <StatTile label="🆘 Needs help" tone="bad" value={weakest.zone_name} />
              </div>
              <p className="text-sm text-slate-600">
                {strongest.zone_name} had {num(strongest.orders)} orders and earned the platform {money(strongest.platform_commission)}.{' '}
                {weakest.zone_name} had {num(weakest.orders)} orders with {num(weakest.active_businesses)} active
                businesses{Number(weakest.active_businesses) === 0 ? ', so it needs businesses first' : ''}.
              </p>
            </>
          )}

          <div className="grid gap-6 lg:grid-cols-3">
            <Card title="Orders in the period">
              <BarChart format={num} data={rows.map((r) => ({ label: r.zone_name, value: r.orders, color: barColor(r) }))} />
            </Card>
            <Card title="Platform commission">
              <BarChart format={money} data={rows.map((r) => ({ label: r.zone_name, value: r.platform_commission, color: barColor(r) }))} />
            </Card>
            <Card title="Avg delivery time (lower is better)">
              <BarChart format={minutes} color="#0ea5e9"
                data={rows.filter((r) => r.avg_delivery_minutes != null).map((r) => ({ label: r.zone_name, value: r.avg_delivery_minutes }))}
                emptyText="No delivered orders yet." />
            </Card>
          </div>

          <Card title="All zones, strongest first">
            <DataTable
              rows={rows}
              emptyText="There are no zones."
              rowClass={(r) => (r === strongest ? 'bg-emerald-50' : r === weakest ? 'bg-rose-50' : 'hover:bg-slate-50')}
              columns={[
                {
                  key: 'zone_name', label: 'Zone',
                  render: (r) => (
                    <span className="inline-flex items-center gap-2">
                      {r.zone_name}
                      {r === strongest && <Badge value="Strongest" tone="green" />}
                      {r === weakest && <Badge value="Needs help" tone="red" />}
                    </span>
                  ),
                },
                { key: 'active_businesses', label: 'Active businesses', render: (r) => num(r.active_businesses), numeric: true },
                { key: 'orders', label: 'Orders (period)', render: (r) => num(r.orders), numeric: true },
                { key: 'avg_order_total', label: 'Avg order (period)', render: (r) => money(r.avg_order_total), numeric: true },
                { key: 'platform_commission', label: 'Commission (period)', render: (r) => money(r.platform_commission), numeric: true },
                { key: 'deliveries', label: 'Deliveries (all time)', render: (r) => num(r.deliveries), numeric: true },
                { key: 'avg_delivery_minutes', label: 'Avg delivery (all time)', render: (r) => minutes(r.avg_delivery_minutes), numeric: true },
              ]}
            />
            <p className="mt-3 text-xs text-slate-500">
              Orders, average order and commission (10% of sales) cover the chosen period and skip cancelled orders.
              Delivery numbers are for all time, as ZoneDeliveryPerformance reports them.
            </p>
          </Card>
        </>
      )}
    </PageShell>
  );
}
