import { getAuthSession } from '../features/auth/api/authSession.js';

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
  const ct = response.headers.get('content-type');
  if (ct && ct.includes('application/json')) {
    try { result = await response.json(); } catch { result = null; }
  }

  if (!response.ok) {
    throw new Error(result?.message || fallbackMessage);
  }
  return result;
}

// ─── Langages ────────────────────────────────────────────────────────────────

export async function getLanguages(profileId) {
  const data = await request(`/api/profiles/${profileId}/languages`, { method: 'GET' }, 'Impossible de récupérer les langages.');
  return data?.languages ?? [];
}

export async function updateLanguages(profileId, languages) {
  const data = await request(
    `/api/profiles/${profileId}/languages`,
    { method: 'PUT', body: JSON.stringify({ languages }) },
    'Impossible de mettre à jour les langages.'
  );
  return data?.languages ?? languages;
}

// ─── Compétences ─────────────────────────────────────────────────────────────

export async function getSkills(profileId) {
  return request(`/api/profiles/${profileId}/skills`, { method: 'GET' }, 'Impossible de récupérer les compétences.');
}

export async function addSkill(profileId, { name, type }) {
  return request(
    `/api/profiles/${profileId}/skills`,
    { method: 'PUT', body: JSON.stringify({ name, type }) },
    'Impossible d\'ajouter la compétence.'
  );
}

export async function removeSkill(profileId, skillId) {
  return request(
    `/api/profiles/${profileId}/skills/${skillId}`,
    { method: 'DELETE' },
    'Impossible de supprimer la compétence.'
  );
}

// ─── Biographie ──────────────────────────────────────────────────────────────

export async function getBio(profileId) {
  const data = await request(`/api/profiles/${profileId}/bio`, { method: 'GET' }, 'Impossible de récupérer la biographie.');
  return data?.bio ?? '';
}

export async function updateBio(profileId, bio) {
  return request(
    `/api/profiles/${profileId}/bio`,
    { method: 'PUT', body: JSON.stringify({ bio }) },
    'Impossible d\'enregistrer la biographie.'
  );
}
