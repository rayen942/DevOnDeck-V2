import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');
const offresUrl = `${apiBaseUrl}/api/organisation/offres`;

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
    const firstFieldError = result?.fields && Object.values(result.fields)[0];
    throw new Error(firstFieldError || result?.message || fallbackMessage);
  }
  return result;
}

/** US-13 : offres créées par l'organisation connectée. */
export function listOffres({ signal } = {}) {
  return request(offresUrl, { signal }, 'Impossible de charger vos offres.');
}

/** US-12 : publication d'une offre (titre, description, ville, compétences). */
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

/** Met à jour une offre existante appartenant à l'organisation connectée. */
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

/** US-14 : suppression d'une offre. */
export function deleteOffre(id) {
  return request(`${offresUrl}/${id}`, { method: 'DELETE' }, 'La suppression de l’offre a échoué.');
}

