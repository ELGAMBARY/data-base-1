// 3.3f Market.
// Question: what sells most on the platform, and which businesses do customers love or avoid?
// Uses: TopSellingProducts (4.2.g), BusinessRatingsSummary (4.2.c)

import { useLoad } from '../api';
import { Alert, Badge, Card, DataTable, PageShell } from '../components/ui';
import { BarChart, StarBar } from '../components/charts';
import { money, num } from '../format';

export default function MarketPage() {
  const { data, error } = useLoad('/reports/market');

  const ratings = data?.ratings || [];
  const rated = ratings.filter((r) => Number(r.ratings_count) > 0);
  const sorted = (dir) => [...rated].sort((a, b) =>
    dir * (Number(b.avg_rating) - Number(a.avg_rating)) || Number(b.ratings_count) - Number(a.ratings_count));
  // Love: 4★ and up. Avoid: under 3★.
  const loved = sorted(1).filter((r) => Number(r.avg_rating) >= 4).slice(0, 5);
  const avoided = sorted(-1).filter((r) => Number(r.avg_rating) < 3).slice(0, 5);
  const unrated = ratings.length - rated.length;
  const products = (data?.products || []).map((p, i) => ({ ...p, rank: i + 1 }));

  const ratingColumns = [
    { key: 'business_name', label: 'Business' },
    { key: 'avg_rating', label: 'Avg rating', render: (r) => <StarBar value={r.avg_rating} />, numeric: true },
    { key: 'ratings_count', label: 'Ratings', render: (r) => num(r.ratings_count), numeric: true },
  ];

  return (
    <PageShell title="Market" question="What sells most on the platform, and which businesses do customers love or avoid?">
      {error && <Alert type="error">{error}</Alert>}

      <Card title="🔥 Top 10 selling products">
        {products.length > 0 && (
          <div className="mb-5">
            <BarChart
              format={(v) => `${num(v)} sold`}
              data={products.map((p) => ({
                label: p.product_name,
                value: p.units_sold,
                color: p.business_type === 'Pharmacy' ? '#a855f7' : '#ec4899',
              }))}
            />
            <p className="mt-3 flex gap-4 text-xs text-slate-500">
              <span className="inline-flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-sm bg-pink-500" />Restaurant</span>
              <span className="inline-flex items-center gap-1.5"><span className="h-2.5 w-2.5 rounded-sm bg-purple-500" />Pharmacy</span>
            </p>
          </div>
        )}
        <DataTable
          rows={data ? products : null}
          emptyText="Nothing has been sold yet."
          columns={[
            { key: 'rank', label: '#', numeric: false },
            { key: 'product_name', label: 'Product' },
            { key: 'business_name', label: 'Business' },
            { key: 'business_type', label: 'Type', render: (r) => <Badge value={r.business_type} /> },
            { key: 'units_sold', label: 'Units sold', render: (r) => num(r.units_sold), numeric: true },
            { key: 'total_revenue', label: 'Revenue', render: (r) => money(r.total_revenue), numeric: true },
          ]}
        />
      </Card>

      <div className="grid gap-6 lg:grid-cols-2">
        <Card title="💚 Customers love (4★ and up)">
          <DataTable rows={data ? loved : null} columns={ratingColumns}
            emptyText="No business averages 4★ or more yet." rowClass={() => 'bg-emerald-50/60'} />
        </Card>
        <Card title="💔 Customers avoid (under 3★)">
          <DataTable rows={data ? avoided : null} columns={ratingColumns}
            emptyText="No business averages under 3★." rowClass={() => 'bg-rose-50/60'} />
        </Card>
      </div>
      {data && unrated > 0 && (
        <p className="text-xs text-slate-500">
          {unrated} business{unrated > 1 ? 'es have' : ' has'} no ratings yet, so {unrated > 1 ? 'they are' : 'it is'} not ranked.
        </p>
      )}
    </PageShell>
  );
}
