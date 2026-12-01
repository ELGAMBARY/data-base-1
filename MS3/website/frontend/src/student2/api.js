// Small fetch wrapper for Student 2's endpoints.
// Vite dev server: add a proxy in vite.config.js so /api goes to Express:
//   server: { proxy: { '/api': 'http://localhost:5050' } }

import { useCallback, useEffect, useState } from 'react';

export async function api(path, { method = 'GET', body } = {}) {
  let res;
  try {
    res = await fetch(`/api/admin${path}`, {
      method,
      credentials: 'include',
      headers: body ? { 'Content-Type': 'application/json' } : undefined,
      body: body ? JSON.stringify(body) : undefined,
    });
  } catch {
    return { ok: false, message: 'Cannot reach the server. Check your connection and try again.' };
  }
  let data = {};
  try { data = await res.json(); } catch { /* empty body */ }
  if (res.status === 401) {
    window.location.assign('/'); // back to the start page to log in
  }
  return { ...data, ok: res.ok && data.ok !== false };
}

// Loads data when the page opens; reload() fetches it again after a change.
export function useLoad(path) {
  const [state, setState] = useState({ loading: true, data: null, error: null });
  const reload = useCallback(async () => {
    if (!path) return;
    setState((s) => ({ ...s, loading: true }));
    const r = await api(path);
    setState({ loading: false, data: r.ok ? r : null, error: r.ok ? null : r.message });
  }, [path]);
  useEffect(() => { reload(); }, [reload]);
  return { ...state, reload };
}

// The signed-in admin, to hide Super Admin features from Zone Admins.
export function useMe() {
  const { data } = useLoad('/me');
  return data || { isSuper: false };
}
