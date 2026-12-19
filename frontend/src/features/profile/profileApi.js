import { getAuthSession } from '../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_URL ??
  import.meta.env.VITE_API_BASE_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

async function request(path, options = {}, fallbackMessage = 'Une erreur est survenue.') {
  const session = getAuthSession();
  if (!session) throw new Error('Votre session a expiré. Veuillez vous reconnecter.');

  let response;
  try {
    response = await fetch(`${apiBaseUrl}${path}`, {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${session.token}`,
        ...(options.headers || {}),
      },
      ...options,
    });
  } catch {
    throw new Error('Impossible de contacter le serveur. Vérifiez que le backend est démarré.');
  }

  let result = null;
  const contentType = response.headers.get('content-type');
  if (contentType && contentType.includes('application/json')) {
    try {
      result = await response.json();
    } catch {
      result = null;
    }
  }

  if (!response.ok) {
    throw new Error(result?.message || fallbackMessage);
  }
  return result;
}

// [US-08 | T5] Charge les langages et leurs niveaux
export async function getLanguages(profileId) {
  const data = await request(
    `/api/profiles/${profileId}/languages`,
    { method: 'GET' },
    'Impossible de récupérer les langages.'
  );
  return data?.languages ?? [];
}

// [US-08 | T5] Remplace la sélection de langages du profil
export async function updateLanguages(profileId, languages) {
  const data = await request(
    `/api/profiles/${profileId}/languages`,
    { method: 'PUT', body: JSON.stringify({ languages }) },
    'Impossible de mettre à jour les langages.'
  );
  return data?.languages ?? languages;
}

// [US-09 | T4] Charge les compétences du profil
export async function getSkills(profileId) {
  return request(
    `/api/profiles/${profileId}/skills`,
    { method: 'GET' },
    'Impossible de récupérer les compétences.'
  );
}

// [US-09 | T4] Ajoute une compétence au profil
export async function addSkill(profileId, { name, type }) {
  return request(
    `/api/profiles/${profileId}/skills`,
    { method: 'POST', body: JSON.stringify({ name, type }) },
    'Impossible d\'ajouter la compétence.'
  );
}

// [US-09 | T4] Supprime une compétence du profil
export async function removeSkill(profileId, skillId) {
  return request(
    `/api/profiles/${profileId}/skills/${skillId}`,
    { method: 'DELETE' },
    'Impossible de supprimer la compétence.'
  );
}

// [US-10 | T4] Charge la biographie du profil
export async function getBio(profileId) {
  const data = await request(
    `/api/profiles/${profileId}/bio`,
    { method: 'GET' },
    'Impossible de récupérer la biographie.'
  );
  return data?.bio ?? '';
}

// [US-10 | T4] Enregistre la biographie du profil
export async function updateBio(profileId, bio) {
  return request(
    `/api/profiles/${profileId}/bio`,
    { method: 'PUT', body: JSON.stringify({ bio }) },
    'Impossible d\'enregistrer la biographie.'
  );
}
