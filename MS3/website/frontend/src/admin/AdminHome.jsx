// 3.2a My home page shows my name, my role and, for a Zone Admin, my zone.
// 3.3a The platform dashboard is on the admin home page; reports are reached from here.

import { Link } from 'react-router-dom';
import { isSuperAdmin, useAuth } from '../auth';
import PlatformDashboard from '../student2/pages/PlatformDashboard';

const REPORTS = [
  { to: '/admin/reports/zones', icon: '🗺️', title: 'Zone comparison', text: 'Which zone is strongest, and which needs help?' },
  { to: '/admin/reports/revenue', icon: '💰', title: 'Revenue of a day', text: 'Where did the money come from, and what did we earn?' },
  { to: '/admin/reports/riders', icon: '🛵', title: 'Riders', text: 'Who are the best riders, and who is falling behind?' },
  { to: '/admin/reports/market', icon: '📈', title: 'Market', text: 'What sells most, and which businesses do customers love?' },
];

export default function AdminHome() {
  const { user } = useAuth();
  const isSuper = isSuperAdmin(user);

  return (
    <div className="mx-auto max-w-6xl space-y-6 px-4 py-8">
      <section className="rounded-2xl bg-gradient-to-r from-pink-600 to-rose-600 p-6 text-white shadow-sm">
        <p className="text-sm text-pink-100">Welcome back</p>
        <h1 className="mt-1 text-3xl font-semibold">{user?.name}</h1>
        <div className="mt-3 flex flex-wrap gap-2 text-sm">
          <span className="rounded-full bg-white/20 px-3 py-1">{user?.role}</span>
          {!isSuper && user?.zone && <span className="rounded-full bg-white/20 px-3 py-1">Zone: {user.zone}</span>}
        </div>
      </section>

      <PlatformDashboard />

      <section>
        <h2 className="mb-3 text-lg font-medium text-slate-800">Platform insights</h2>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
          {REPORTS.map((r) => (
            <Link key={r.to} to={r.to}
              className="group rounded-2xl border border-slate-200 bg-white p-5 shadow-sm transition hover:-translate-y-0.5 hover:shadow-md">
              <div className="text-2xl">{r.icon}</div>
              <div className="mt-2 font-medium text-slate-900 group-hover:text-pink-600">{r.title}</div>
              <p className="mt-1 text-sm text-slate-500">{r.text}</p>
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
