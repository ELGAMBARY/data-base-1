import { useState } from 'react';
import { api } from '../api';

// Runs a report endpoint for a date range (or a day) and keeps the result.
export function useReport(path) {
  const [state, setState] = useState({ data: null, error: null, busy: false });
  async function run(query) {
    setState((s) => ({ ...s, busy: true, error: null }));
    const r = await api(`${path}?${new URLSearchParams(query)}`);
    setState({ busy: false, data: r.ok ? r : null, error: r.ok ? null : r.message });
  }
  return { ...state, run };
}
