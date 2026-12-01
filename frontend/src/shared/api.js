export async function api(path, body, options = {}) {
  const response = await fetch('/api' + path, {
    credentials: 'same-origin', ...options,
    ...(body === undefined ? {} : {method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(body)})
  });
  const data = await response.json().catch(() => null);
  if (!response.ok) {
    if (response.status === 401 && path !== '/login') window.dispatchEvent(new Event('droply:expired'));
    throw new Error(data?.message || 'The service is unavailable. Please try again.');
  }
  return data;
}
