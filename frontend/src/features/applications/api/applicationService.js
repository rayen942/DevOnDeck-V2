import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const applicationsUrl = `${apiBaseUrl}/api/developer/applications`;

async function request(url, { method = 'GET', body, signal } = {}) {
  const session = getAuthSession();
  if (!session || session.role !== 'DEVELOPPEUR') {
    throw new Error('Connectez-vous avec un compte développeur pour consulter vos candidatures.');
  }

  let response;
  try {
    response = await fetch(url, {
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
      result = null;
    }
  }

  if (!response.ok) {
    throw new Error(result?.message || result?.detail || 'Impossible de charger vos candidatures.');
  }
  return result;
}

export function getApplications({ signal } = {}) {
  return request(applicationsUrl, { signal });
}

export function applyToOffer(jobOfferId) {
  return request(applicationsUrl, {
    method: 'POST',
    body: { jobOfferId },
  });
}
