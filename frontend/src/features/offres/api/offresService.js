/** US 12, 13, 14 et modification : appels API des offres de l'organisation. */
import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const offresUrl = `${apiBaseUrl}/api/organisation/offres`;

/** Erreur dédiée aux réponses 401, utilisée pour préserver les mutations déjà confirmées. */
export class SessionExpiredError extends Error {
  constructor() {
    super('Votre session a expiré. Veuillez vous reconnecter.');
    this.name = 'SessionExpiredError';
  }
}

async function request(url, options = {}, fallbackMessage) {
  const session = getAuthSession();
  if (!session) throw new SessionExpiredError();

  let response;
  try {
    response = await fetch(url, {
      ...options,
      headers: {
        ...(options.body ? { 'Content-Type': 'application/json' } : {}),
        Authorization: `Bearer ${session.token}`,
      },
    });
  } catch (error) {
    if (options.signal?.aborted) throw error;
    throw new Error('Impossible de contacter le serveur. Vérifiez que le backend est démarré.');
  }

  // Le serveur invalide la session sur 401 ; les autres statuts gardent leur message métier.
  if (response.status === 401) {
    throw new SessionExpiredError();
  }

  let result = null;
  if (response.headers.get('content-type')?.includes('json')) {
    try {
      result = await response.json();
    } catch {
      result = null;
    }
  }

  if (!response.ok) {
    // Les validations et conflits (notamment 409) conservent le message du serveur.
    const firstFieldError = result?.fields && Object.values(result.fields)[0];
    throw new Error(firstFieldError || result?.message || fallbackMessage);
  }
  return result;
}

/** US 13 : récupère en 200 les offres filtrées côté serveur pour l'organisation connectée. */
export function listOffres({ signal } = {}) {
  return request(offresUrl, { signal }, 'Impossible de charger vos offres.');
}

/** US 12 : publie l'offre et renvoie la réponse serveur ou son erreur de validation. */
export function createOffre({ title, description, ville, skills }) {
  return request(
    offresUrl,
    {
      method: 'POST',
      body: JSON.stringify({ title: title.trim(), description: description.trim(), ville, skills }),
    },
    'La publication de l’offre a échoué.',
  );
}

/** Extension US 12/13 : modifie une offre détenue par l'organisation connectée. */
export function updateOffre(id, { title, description, secteur, ville, skills }) {
  return request(
    `${offresUrl}/${id}`,
    {
      method: 'PUT',
      body: JSON.stringify({ title: title.trim(), description: description.trim(), secteur, ville, skills }),
    },
    'La modification de l’offre a échoué.',
  );
}

/** US 14 : supprime une offre de l'organisation connectée ; le succès API est 204 sans corps. */
export function deleteOffre(id) {
  return request(`${offresUrl}/${id}`, { method: 'DELETE' }, 'La suppression de l’offre a échoué.');
}

