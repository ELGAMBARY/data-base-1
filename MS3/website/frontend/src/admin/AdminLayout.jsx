// Menu bar shown on every admin page, with Log out (3.1b, 3.1c).

import { NavLink, Outlet, useNavigate } from 'react-router-dom';
import { isSuperAdmin, useAuth } from '../auth';
import Logo from '../brand/Logo';
import { Badge } from '../student2/components/ui';

// Student 1 adds their admin pages here too.
// superOnly: hidden from Zone Admins (3.2a).
export const ADMIN_MENU = [
  { to: '/admin', label: 'Home', end: true },
  // Student 1:
  { to: '/admin/businesses/pending', label: 'Approvals' },
  { to: '/admin/businesses', label: 'Businesses', end: true },
  { to: '/admin/admins', label: 'Admins', superOnly: true },
  // Student 2:
  { to: '/admin/vouchers', label: 'Vouchers' },
  { to: '/admin/blacklist', label: 'Blacklist' },
  { to: '/admin/zones', label: 'Zones' },
  { to: '/admin/reports/zones', label: 'Zone comparison' },
  { to: '/admin/reports/revenue', label: 'Revenue' },
  { to: '/admin/reports/riders', label: 'Riders' },
  { to: '/admin/reports/market', label: 'Market' },
];

const linkClass = ({ isActive }) =>
  `whitespace-nowrap rounded-lg px-3 py-1.5 text-sm font-medium transition ${
    isActive ? 'bg-pink-600 text-white' : 'text-slate-600 hover:bg-slate-100 hover:text-slate-900'
  }`;

export default function AdminLayout() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const isSuper = isSuperAdmin(user);

  async function doLogout() {
    await logout();
    navigate('/', { replace: true });
  }

  return (
    <div className="min-h-screen bg-pink-50">
      <header className="sticky top-0 z-40 border-b border-slate-200 bg-white/90 backdrop-blur">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-3">
          <NavLink to="/admin" className="shrink-0"><Logo size={32} suffix="Admin" /></NavLink>
          <div className="flex items-center gap-3">
            <div className="hidden text-right sm:block">
              <div className="text-sm font-medium text-slate-900">{user?.name}</div>
              <div className="mt-0.5 flex justify-end gap-1">
                <Badge value={user?.role} />
                {user?.zone && <Badge value={user.zone} tone="slate" />}
              </div>
            </div>
            <button onClick={doLogout} className="rounded-lg border border-slate-300 px-3 py-1.5 text-sm text-slate-700 hover:bg-slate-50">
              Log out
            </button>
          </div>
        </div>
        <nav className="mx-auto flex max-w-6xl gap-1 overflow-x-auto px-4 pb-3">
          {ADMIN_MENU.filter((m) => !m.superOnly || isSuper).map((m) => (
            <NavLink key={m.to} to={m.to} end={m.end} className={linkClass}>{m.label}</NavLink>
          ))}
        </nav>
      </header>
      <main>
        <Outlet />
      </main>
    </div>
  );
}
