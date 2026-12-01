// 3.1c The website opens on a start page with Login and Register for each
// user type (admins only log in).

import { Link, Navigate } from 'react-router-dom';
import { useAuth } from '../auth';
import { LogoMark } from '../brand/Logo';

const TYPES = [
  { type: 'customer', title: 'Customer', text: 'Order from local businesses and track your delivery.', icon: '🛍️', register: true },
  { type: 'partner', title: 'Partner', text: 'Sell your products and grow your business.', icon: '🏪', register: true },
  { type: 'rider', title: 'Rider', text: 'Deliver orders in your zone and earn.', icon: '🛵', register: true },
  { type: 'admin', title: 'Admin', text: 'Run the platform: zones, businesses and reports.', icon: '🛡️', register: false },
];

export default function StartPage() {
  const { user, loading } = useAuth();
  if (!loading && user) return <Navigate to={`/${user.type}`} replace />;

  return (
    <div className="min-h-screen bg-gradient-to-br from-pink-100 via-pink-50 to-rose-100">
      <div className="mx-auto max-w-5xl px-4 py-16">
        <div className="text-center">
          <div className="flex justify-center"><LogoMark size={72} /></div>
          <h1 className="mt-5 text-5xl font-extrabold tracking-tight text-slate-900">
            <span className="text-pink-500">Quick</span><span className="text-slate-900">Bite</span>
          </h1>
          <p className="mt-3 text-lg text-slate-600">Food and pharmacy from your neighbourhood, at your door fast.</p>
        </div>

        <div className="mt-12 grid gap-5 sm:grid-cols-2">
          {TYPES.map((t) => (
            <div key={t.type} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-sm transition hover:shadow-md">
              <div className="flex items-center gap-3">
                <span className="text-3xl">{t.icon}</span>
                <h2 className="text-xl font-semibold text-slate-900">{t.title}</h2>
              </div>
              <p className="mt-2 text-sm text-slate-600">{t.text}</p>
              <div className="mt-5 flex gap-3">
                <Link to={`/login/${t.type}`} className="rounded-lg bg-pink-600 px-4 py-2 text-sm font-medium text-white hover:bg-pink-700">
                  Log in
                </Link>
                {t.register && (
                  <Link to={`/register/${t.type}`} className="rounded-lg border border-slate-300 px-4 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50">
                    Register
                  </Link>
                )}
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
