// Login for every user type: /login/admin, /login/customer, /login/partner, /login/rider.
// The backend route for each type is POST /api/auth/<type>/login.
// Admin is done; the other types work as soon as their backend route exists.

import { useState } from 'react';
import { Link, Navigate, useNavigate, useParams } from 'react-router-dom';
import { useAuth } from '../auth';
import Logo from '../brand/Logo';

const TITLES = { admin: 'Admin', customer: 'Customer', partner: 'Partner', rider: 'Rider' };

export default function LoginPage() {
  const { type } = useParams();
  const { login } = useAuth();
  const navigate = useNavigate();
  const [form, setForm] = useState({ username: '', password: '' });
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);

  if (!TITLES[type]) return <Navigate to="/" replace />;

  async function submit(e) {
    e.preventDefault();
    if (!form.username.trim() || !form.password) return setError('Enter your username and password.');
    setBusy(true);
    const r = await login(type, form.username.trim(), form.password);
    setBusy(false);
    if (r.ok) navigate(`/${type}`, { replace: true });
    else setError(r.message || 'Wrong username or password.');
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-gradient-to-br from-pink-100 via-pink-50 to-rose-100 px-4">
      <form onSubmit={submit} className="w-full max-w-sm rounded-2xl border border-slate-200 bg-white p-8 shadow-sm">
        <div className="flex items-center justify-between">
          <Logo size={30} />
          <Link to="/" className="text-sm text-pink-600 hover:underline">← Back</Link>
        </div>
        <h1 className="mt-4 text-2xl font-semibold text-slate-900">{TITLES[type]} login</h1>

        {error && <div role="alert" className="mt-4 rounded-lg border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-800">{error}</div>}

        <label className="mt-6 block text-sm">
          <span className="mb-1 block font-medium text-slate-700">Username</span>
          <input autoFocus autoComplete="username" value={form.username}
            onChange={(e) => setForm({ ...form, username: e.target.value })}
            className="w-full rounded-lg border border-slate-300 px-3 py-2 focus:border-pink-500 focus:outline-none focus:ring-2 focus:ring-pink-200" />
        </label>
        <label className="mt-4 block text-sm">
          <span className="mb-1 block font-medium text-slate-700">Password</span>
          <input type="password" autoComplete="current-password" value={form.password}
            onChange={(e) => setForm({ ...form, password: e.target.value })}
            className="w-full rounded-lg border border-slate-300 px-3 py-2 focus:border-pink-500 focus:outline-none focus:ring-2 focus:ring-pink-200" />
        </label>

        <button type="submit" disabled={busy}
          className="mt-6 w-full rounded-lg bg-pink-600 py-2.5 text-sm font-medium text-white hover:bg-pink-700 disabled:opacity-50">
          {busy ? 'Logging in…' : 'Log in'}
        </button>

        {type !== 'admin' && (
          <p className="mt-4 text-center text-sm text-slate-600">
            No account? <Link to={`/register/${type}`} className="text-pink-600 hover:underline">Register</Link>
          </p>
        )}
      </form>
    </div>
  );
}
