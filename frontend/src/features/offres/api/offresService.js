import { apiRequest } from '../../../shared/api/apiClient.js';

const OFFRES_PATH = '/api/organisation/offres';

export class SessionExpiredError extends Error {
  constructor() {
    super('Votre session a expiré. Veuillez vous reconnecter.');
    this.name = 'SessionExpiredError';
  }
}

function offresRequest(path, options, fallbackMessage) {
  return apiRequest(path, {
    ...options,
    preferFieldError: true,
    fallbackMessage,
    onUnauthorized: () => new SessionExpiredError(),
  });
}

/** US-13 : offres créées par l'organisation connectée. */
export function listOffres({ signal } = {}) {
  return offresRequest(OFFRES_PATH, { signal }, 'Impossible de charger vos offres.');
}

/** US-12 : publication d'une offre (titre, description, secteur, ville, compétences). */
export function createOffre({ title, description, secteur, ville, skills }) {
  return offresRequest(
    OFFRES_PATH,
    {
      method: 'POST',
      body: { title: title.trim(), description: description.trim(), secteur, ville, skills },
    },
    'La publication de l’offre a échoué.',
  );
}

/** Met à jour une offre existante appartenant à l'organisation connectée. */
export function updateOffre(id, { title, description, secteur, ville, skills }) {
  return offresRequest(
    `${OFFRES_PATH}/${id}`,
    {
      method: 'PUT',
      body: { title: title.trim(), description: description.trim(), secteur, ville, skills },
    },
    'La modification de l’offre a échoué.',
  );
}

/** US-14 : suppression d'une offre. */
export function deleteOffre(id) {
  return offresRequest(
    `${OFFRES_PATH}/${id}`,
    { method: 'DELETE' },
    'La suppression de l’offre a échoué.',
  );
}
