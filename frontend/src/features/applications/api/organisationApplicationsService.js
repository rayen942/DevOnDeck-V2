import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const applicationsUrl = `${apiBaseUrl}/api/organisation/applications`;

async function request(path, { method = 'GET', body, signal } = {}) {
  const session = getAuthSession();
  if (!session || session.role !== 'ORGANISATION') {
    throw new Error('Connectez-vous avec un compte organisation pour consulter les candidatures.');
  }

  let response;
  try {
    response = await fetch(`${applicationsUrl}${path}`, {
      method,
      signal,
      headers: {
        Authorization: `Bearer ${session.token}`,
        ...(body ? { 'Content-Type': 'application/json' } : {}),
      },
      ...(body ? { body: JSON.stringify(body) } : {}),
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
      if (response.ok) {
        throw new Error('Le serveur a renvoyé une réponse invalide.');
      }
    }
  }

  if (!response.ok) {
    throw new Error(result?.message || result?.detail || 'Impossible de traiter la candidature.');
  }
  return result;
}

export function getOrganisationApplications({ signal } = {}) {
  return request('', { signal });
}

export function updateOrganisationApplicationStatus(id, status) {
  return request(`/${id}/status`, {
    method: 'PUT',
    body: { status },
  });
}
