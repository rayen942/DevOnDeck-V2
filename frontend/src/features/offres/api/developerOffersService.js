import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const developerOffersUrl = `${apiBaseUrl}/api/developer/offers`;

export async function getDeveloperOffers({ signal } = {}) {
  const session = getAuthSession();
  if (!session || session.role !== 'DEVELOPPEUR') {
    throw new Error('Connectez-vous avec un compte développeur pour consulter les offres.');
  }

  let response;
  try {
    response = await fetch(developerOffersUrl, {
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
    throw new Error(result?.message || result?.detail || 'Impossible de charger les offres.');
  }
  return result;
}
