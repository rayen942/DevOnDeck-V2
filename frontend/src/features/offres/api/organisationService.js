/** API du profil organisation utilisé dans la page de gestion des offres (US 12 à 14). */
import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const sessionUrl = `${apiBaseUrl}/api/organisation/session`;

async function request(method, profile, signal) {
  const session = getAuthSession();
  if (!session) throw new Error('Votre session a expiré. Veuillez vous reconnecter.');

  let response;
  try {
    response = await fetch(sessionUrl, {
      method,
      signal,
      headers: {
        Authorization: `Bearer ${session.token}`,
        ...(profile ? { 'Content-Type': 'application/json' } : {}),
      },
      ...(profile ? { body: JSON.stringify(profile) } : {}),
    });
  } catch (error) {
    if (signal?.aborted) throw error;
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
    const firstFieldError = result?.fields && Object.values(result.fields)[0];
    throw new Error(firstFieldError || result?.message || 'Impossible de charger le profil organisation.');
  }
  return result;
}

/** Lit le profil de la session organisation courante. */
export function getOrganisationSession({ signal } = {}) {
  return request('GET', null, signal);
}

/** Enregistre les coordonnées modifiées du profil organisation. */
export function updateOrganisationProfile(profile) {
  return request('PUT', profile);
}
