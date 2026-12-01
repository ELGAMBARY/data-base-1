// 3.3a Platform dashboard, shown on the admin home page.
// Question: is the platform healthy today, and is anything wrong?
// Uses: Platform_Health_Snapshot (4.8.d), Reconcile_Order_Totals (4.8.b)

import { useLoad } from '../api';
import { Alert, Card, DataTable, StatTile } from '../components/ui';
import { minutes, money, num } from '../format';

export default function PlatformDashboard() {
  const { data, loading, error, reload } = useLoad('/dashboard');

  if (loading && !data) return <Card title="Platform today"><p className="text-sm text-slate-400">Loading…</p></Card>;
  if (error) return <Alert type="error">{error}</Alert>;

  const h = data.health || {};
  const mismatches = data.mismatches || [];
  const healthy = mismatches.length === 0 && !(h.low_ratings_today > 0) && h.available_riders > 0;

  return (
    <div className="space-y-4">
      {mismatches.length > 0 && (
        <Alert type="warning">
          <strong>⚠️ {mismatches.length} order{mismatches.length > 1 ? 's do' : ' does'} not add up.</strong>{' '}
          The order total, the sum of its parts or its payment disagree. Check the orders listed below.
        </Alert>
      )}

      <Card
        title={healthy ? '✅ The platform is healthy today' : 'Platform today'}
        actions={<button onClick={reload} className="text-sm text-pink-600 hover:underline">Refresh</button>}
      >
        <div className="grid grid-cols-2 gap-3 md:grid-cols-5">
          <StatTile label="Active businesses" value={num(h.active_businesses)} />
          <StatTile label="Available riders" value={num(h.available_riders)} tone={h.available_riders > 0 ? 'good' : 'bad'} />
          <StatTile label="Orders today" value={num(h.orders_today)} />
          <StatTile label="Avg delivery today" value={minutes(h.avg_delivery_time_today)} />
          <StatTile label="Low ratings today (≤ 2★)" value={num(h.low_ratings_today)} tone={h.low_ratings_today > 0 ? 'bad' : 'default'} />
        </div>
        {!(h.available_riders > 0) && (
          <p className="mt-3 text-sm text-rose-700">No rider is available right now, so customers cannot check out.</p>
        )}
      </Card>

      {mismatches.length > 0 && (
        <Card title="Orders whose totals do not match">
          <DataTable
            rows={mismatches}
            rowClass={() => 'bg-amber-50/60'}
            columns={[
              { key: 'order_id', label: 'Order', render: (r) => `#${r.order_id}`, numeric: false },
              { key: 'expected_total', label: 'Parts minus discount', render: (r) => money(r.expected_total), numeric: true },
              { key: 'order_total', label: 'Order total', render: (r) => money(r.order_total), numeric: true },
              {
                key: 'payment_amount', label: 'Paid', numeric: true,
                render: (r) => (r.payment_amount == null ? <span className="text-rose-700">No payment</span> : money(r.payment_amount)),
              },
            ]}
          />
        </Card>
      )}
    </div>
  );
}
