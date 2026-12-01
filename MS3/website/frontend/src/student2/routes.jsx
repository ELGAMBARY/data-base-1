// Student 2's pages, ready for the team's router and admin menu.
//
// In App.jsx (react-router-dom), inside the admin routes:
//   import { student2Routes } from './student2/routes';
//   {student2Routes.map((r) => <Route key={r.path} path={r.path} element={r.element} />)}
//
// In the admin menu (navigation by links, never by typing URLs — 3.1b):
//   {student2Routes.map((r) => <NavLink key={r.path} to={r.path}>{r.label}</NavLink>)}
//
// On the admin home page (3.3a):
//   import PlatformDashboard from './student2/pages/PlatformDashboard';

import VouchersPage from './pages/VouchersPage';
import BlacklistPage from './pages/BlacklistPage';
import ZonesPage from './pages/ZonesPage';
import ZoneComparisonPage from './pages/ZoneComparisonPage';
import DailyRevenuePage from './pages/DailyRevenuePage';
import RidersPage from './pages/RidersPage';
import MarketPage from './pages/MarketPage';

export const student2Routes = [
  { path: '/admin/vouchers', label: 'Vouchers', element: <VouchersPage /> },
  { path: '/admin/blacklist', label: 'Blacklist', element: <BlacklistPage /> },
  { path: '/admin/zones', label: 'Zones', element: <ZonesPage /> },
  { path: '/admin/reports/zones', label: 'Zone comparison', element: <ZoneComparisonPage /> },
  { path: '/admin/reports/revenue', label: 'Daily revenue', element: <DailyRevenuePage /> },
  { path: '/admin/reports/riders', label: 'Riders', element: <RidersPage /> },
  { path: '/admin/reports/market', label: 'Market', element: <MarketPage /> },
];
