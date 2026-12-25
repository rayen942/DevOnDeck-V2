import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

async function request(path, session, signal) {
  let response;
  try {
    response = await fetch(`${apiBaseUrl}${path}`, {
      signal,
      headers: { Authorization: `Bearer ${session.token}` },
    });
  } catch (error) {
    if (signal?.aborted) throw new DOMException('The request was aborted.', 'AbortError');
    throw new Error('Impossible de contacter le serveur. Vérifiez que le backend est démarré.');
  }

  let result = null;
  if (response.headers.get('content-type')?.includes('application/json')) {
    try {
      result = await response.json();
    } catch {
      result = null;
    }
  }

  if (!response.ok) {
    throw new Error(result?.message || result?.detail || 'Impossible de charger le tableau de bord.');
  }
  return result;
}

export function getDashboardStats({ signal } = {}) {
  const session = getAuthSession();
  if (!session) {
    throw new Error('Votre session a expiré. Veuillez vous reconnecter.');
  }

  if (session.role === 'ORGANISATION') {
    return request('/api/organization/dashboard', session, signal);
  }
  if (session.role === 'DEVELOPPEUR') {
    return request('/api/developer/dashboard', session, signal);
  }
  throw new Error('Votre rôle ne permet pas de consulter un tableau de bord.');
}
