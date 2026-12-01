// Remembers who is signed in (3.1d) and protects pages by user type (3.1c).

import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { Navigate } from 'react-router-dom';

const AuthContext = createContext(null);

async function post(url, body) {
  try {
    const res = await fetch(url, {
      method: 'POST',
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
      body: body ? JSON.stringify(body) : undefined,
    });
    const data = await res.json().catch(() => ({}));
    return { ...data, ok: res.ok && data.ok !== false };
  } catch {
    return { ok: false, message: 'Cannot reach the server. Check that the backend is running.' };
  }
}

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  const refresh = useCallback(async () => {
    try {
      const res = await fetch('/api/auth/me', { credentials: 'include' });
      const data = await res.json().catch(() => ({}));
      setUser(res.ok ? data.user : null);
    } catch {
      setUser(null);
    }
    setLoading(false);
  }, []);

  useEffect(() => { refresh(); }, [refresh]);

  // type: 'admin' | 'partner' | 'rider' | 'customer'
  const login = async (type, username, password) => {
    const r = await post(`/api/auth/${type}/login`, { username, password });
    if (r.ok) setUser(r.user);
    return r;
  };

  const logout = async () => {
    await post('/api/auth/logout');
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ user, loading, login, logout, refresh }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => useContext(AuthContext);

export const isSuperAdmin = (user) => !!user && user.type === 'admin' && /super/i.test(user.role || '');

// Wrap the pages of one user type: others are sent to the start page.
export function RequireType({ type, children }) {
  const { user, loading } = useAuth();
  if (loading) {
    return <div className="flex min-h-screen items-center justify-center text-slate-400">Loading…</div>;
  }
  if (!user || user.type !== type) return <Navigate to="/" replace />;
  return children;
}
