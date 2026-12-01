// 3.3e Riders.
// Question: who are the best riders of a period, and who is falling behind?
// Uses: TopRiders (4.4.m), RiderPerformanceSummary (4.2.f)

import { useState } from 'react';
import { Alert, Card, DataTable, DateRange, PageShell } from '../components/ui';
import { daysAgo, num, stars, today } from '../format';
import { useReport } from './reportUtils';
import { BarChart, StarBar } from '../components/charts';

const MEDALS = ['🥇', '🥈', '🥉'];


export default function RidersPage() {
  const [range, setRange] = useState({ from: daysAgo(30), to: today() });
  const report = useReport('/reports/riders');

  const summary = report.data?.summary || [];
  // Falling behind: riders averaging under 3.5★ (lowest first), then riders with no completed delivery.
  const lowRated = summary
    .filter((r) => r.avg_rating != null && Number(r.avg_rating) < 3.5)
    .sort((a, b) => Number(a.avg_rating) - Number(b.avg_rating));
  const noDeliveries = summary.filter((r) => Number(r.completed_deliveries) === 0 && !lowRated.includes(r));
  const behind = [...lowRated, ...noDeliveries].slice(0, 5);
  const all = [...summary].sort((a, b) => Number(b.completed_deliveries) - Number(a.completed_deliveries));

  const summaryColumns = [
    { key: 'rider_name', label: 'Rider' },
    { key: 'zone_name', label: 'Zone' },
    { key: 'completed_deliveries', label: 'Completed deliveries', render: (r) => num(r.completed_deliveries), numeric: true },
    { key: 'avg_rating', label: 'Avg rating', render: (r) => <StarBar value={r.avg_rating} />, numeric: true },
  ];

  return (
    <PageShell title="Riders" question="Who are the best riders of this period, and who is falling behind?">
      <Card>
        <DateRange {...range} busy={report.busy} onChange={setRange} onSubmit={() => report.run(range)} />
      </Card>

      {report.error && <Alert type="error">{report.error}</Alert>}
      {!report.data && !report.error && <p className="text-sm text-slate-500">Choose a period and press Show.</p>}

      {report.data && (
        <>
          <div className="grid gap-6 lg:grid-cols-2">
            <Card title="🏆 Best riders of the period">
              {report.data.top.length > 0 && (
                <div className="mb-4">
                  <BarChart
                    format={(v) => `${num(v)} deliveries`}
                    data={report.data.top.map((r) => ({ label: `${MEDALS[r.rider_rank - 1] || ''} ${r.rider_name}`, value: r.completed_delivery_count }))}
                  />
                </div>
              )}
              <DataTable
                rows={report.data.top}
                emptyText="No rider completed a delivery in this period."
                columns={[
                  { key: 'rider_rank', label: 'Rank', render: (r) => `${MEDALS[r.rider_rank - 1] || ''} ${r.rider_rank}`, numeric: false },
                  { key: 'rider_name', label: 'Rider' },
                  { key: 'completed_delivery_count', label: 'Deliveries', render: (r) => num(r.completed_delivery_count), numeric: true },
                ]}
              />
            </Card>
            <Card title="⚠️ Falling behind">
              <DataTable
                rows={behind}
                emptyText="Nobody is falling behind: every rated rider averages 3.5★ or more."
                rowClass={() => 'bg-rose-50/60'}
                columns={summaryColumns}
              />
              <p className="mt-3 text-xs text-slate-500">Riders under 3.5★ on average, then riders with no completed delivery.</p>
            </Card>
          </div>
          <Card title="All riders (all time)">
            <DataTable rows={all} columns={summaryColumns} emptyText="There are no riders yet." />
          </Card>
        </>
      )}
    </PageShell>
  );
}
