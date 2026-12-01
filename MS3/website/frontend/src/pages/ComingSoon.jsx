// Placeholder for parts other team members are building.
// Replace the matching <Route> in App.jsx with their page when it is ready.

import { Link } from 'react-router-dom';
import { useAuth } from '../auth';

export default function ComingSoon({ title, owner }) {
  const { user, logout } = useAuth();
  return (
    <div className="flex min-h-screen items-center justify-center bg-pink-50 px-4">
      <div className="max-w-md rounded-2xl border border-slate-200 bg-white p-8 text-center shadow-sm">
        <div className="text-4xl">🚧</div>
        <h1 className="mt-3 text-xl font-semibold text-slate-900">{title}</h1>
        <p className="mt-2 text-sm text-slate-600">This part is being built by {owner}.</p>
        <div className="mt-6 flex justify-center gap-3">
          <Link to="/" className="rounded-lg border border-slate-300 px-4 py-2 text-sm text-slate-700 hover:bg-pink-50">Start page</Link>
          {user && <button onClick={logout} className="rounded-lg bg-slate-800 px-4 py-2 text-sm text-white">Log out</button>}
        </div>
      </div>
    </div>
  );
}
