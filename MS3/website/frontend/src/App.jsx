import { Navigate, Route, Routes } from 'react-router-dom';
import { RequireType } from './auth';
import StartPage from './pages/StartPage';
import LoginPage from './pages/LoginPage';
import ComingSoon from './pages/ComingSoon';
import AdminLayout from './admin/AdminLayout';
import AdminHome from './admin/AdminHome';
import { student2Routes } from './student2/routes';

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<StartPage />} />
      <Route path="/login/:type" element={<LoginPage />} />

      {/* Registration pages: Student 3 (partner, rider) and Student 4 (customer) */}
      <Route path="/register/partner" element={<ComingSoon title="Partner registration" owner="Student 3" />} />
      <Route path="/register/rider" element={<ComingSoon title="Rider registration" owner="Student 3" />} />
      <Route path="/register/customer" element={<ComingSoon title="Customer registration" owner="Student 4" />} />

      {/* Admin component */}
      <Route path="/admin" element={<RequireType type="admin"><AdminLayout /></RequireType>}>
        <Route index element={<AdminHome />} />
        {student2Routes.map((r) => (
          <Route key={r.path} path={r.path} element={r.element} />
        ))}
        {/* Student 1 */}
        <Route path="/admin/businesses/pending" element={<ComingSoon title="Pending business approvals" owner="Student 1" />} />
        <Route path="/admin/businesses" element={<ComingSoon title="Business profiles" owner="Student 1" />} />
        <Route path="/admin/admins" element={<ComingSoon title="Admins and zone assignment" owner="Student 1" />} />
      </Route>

      {/* Other home pages */}
      <Route path="/partner/*" element={<RequireType type="partner"><ComingSoon title="Partner home" owner="Student 3" /></RequireType>} />
      <Route path="/rider/*" element={<RequireType type="rider"><ComingSoon title="Rider home" owner="Student 3" /></RequireType>} />
      <Route path="/customer/*" element={<RequireType type="customer"><ComingSoon title="Customer home" owner="Students 4 and 5" /></RequireType>} />

      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
