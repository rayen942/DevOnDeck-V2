import { getAuthSession } from '../features/auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_URL ??
  import.meta.env.VITE_API_BASE_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

const PROFILE_ID_KEY = 'devondeck_profile_id';

function getUserProfileIdKey() {
  const userId = getAuthSession()?.userId;
  return userId === null || userId === undefined ? null : `${PROFILE_ID_KEY}:${userId}`;
}

export function getCurrentProfileId() {
  const key = getUserProfileIdKey();
  if (!key) return null;

  const stored = localStorage.getItem(key) ?? localStorage.getItem(PROFILE_ID_KEY);
  if (!stored) return null;
  const parsed = Number(stored);
  return Number.isNaN(parsed) ? stored : parsed;
}

export function setCurrentProfileId(id) {
  const key = getUserProfileIdKey();
  if (!key) {
    if (id !== null && id !== undefined) {
      throw new Error('Une session développeur est nécessaire pour enregistrer le profil.');
    }
    return;
  }

  if (id === null || id === undefined) {
    localStorage.removeItem(key);
  } else {
    const storedId = String(id);
    localStorage.setItem(key, storedId);
    if (localStorage.getItem(PROFILE_ID_KEY) === storedId) {
      localStorage.removeItem(PROFILE_ID_KEY);
    }
  }
}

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
  } catch (err) {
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
    const errorMsg = result?.message || fallbackMessage;
    throw new Error(errorMsg);
  }

  return result;
}

export async function getProfile(id) {
  return request(`/api/profiles/${id}`, { method: 'GET' }, 'Impossible de récupérer le profil.');
}

export async function createProfile({
  userId = 1,
  title,
  city,
  githubUrl,
  linkedinUrl,
  experienceYears,
}) {
  return request(
    '/api/profiles',
    {
      method: 'POST',
      body: JSON.stringify({
        userId,
        title,
        city: city || null,
        githubUrl: githubUrl || null,
        linkedinUrl: linkedinUrl || null,
        experienceYears: experienceYears ?? null,
      }),
    },
    'Impossible de créer le profil.'
  );
}

export async function updateProfile(id, { title, city, githubUrl, linkedinUrl, experienceYears }) {
  return request(
    `/api/profiles/${id}`,
    {
      method: 'PUT',
      body: JSON.stringify({
        title,
        city: city || null,
        githubUrl: githubUrl || null,
        linkedinUrl: linkedinUrl || null,
        experienceYears: experienceYears ?? null,
      }),
    },
    'Impossible de mettre à jour le profil.'
  );
}

export async function getDeveloperAccount() {
  return request('/api/developers/me', { method: 'GET' }, 'Impossible de récupérer vos informations personnelles.');
}

export async function updateDeveloperAccount({ prenom, nom }) {
  return request(
    '/api/developers/me',
    {
      method: 'PUT',
      body: JSON.stringify({ prenom, nom }),
    },
    'Impossible de mettre à jour vos informations personnelles.'
  );
}

async function requestCv(profileId, options, fallbackMessage) {
  const session = getAuthSession();
  if (!session) throw new Error('Votre session a expiré. Veuillez vous reconnecter.');

  let response;
  try {
    response = await fetch(`${apiBaseUrl}/api/profiles/${profileId}/cv${options.query || ''}`, {
      method: options.method,
      headers: {
        Authorization: `Bearer ${session.token}`,
        ...(options.contentType ? { 'Content-Type': options.contentType } : {}),
      },
      ...(options.body ? { body: options.body } : {}),
    });
  } catch {
    throw new Error('Impossible de contacter le serveur. Vérifiez que le backend est démarré.');
  }

  if (!response.ok) {
    let result = null;
    if (response.headers.get('content-type')?.includes('application/json')) {
      try {
        result = await response.json();
      } catch {
        result = null;
      }
    }
    throw new Error(result?.message || fallbackMessage);
  }
  return response;
}

export async function uploadProfileCv(profileId, file) {
  const response = await requestCv(
    profileId,
    {
      method: 'PUT',
      contentType: 'application/pdf',
      query: `?fileName=${encodeURIComponent(file.name)}`,
      body: file,
    },
    'Impossible de téléverser le CV.'
  );
  return response.json();
}

export async function downloadProfileCv(profileId) {
  const response = await requestCv(
    profileId,
    { method: 'GET' },
    'Impossible de télécharger le CV.'
  );
  const disposition = response.headers.get('content-disposition') || '';
  const encodedName = disposition.match(/filename\*=UTF-8''([^;]+)/i)?.[1];
  const regularName = disposition.match(/filename="?([^";]+)"?/i)?.[1];
  let fileName = regularName || 'CV.pdf';
  if (encodedName) {
    try {
      fileName = decodeURIComponent(encodedName);
    } catch {
      fileName = regularName || fileName;
    }
  }
  return { blob: await response.blob(), fileName };
}

export async function deleteProfileCv(profileId) {
  await requestCv(
    profileId,
    { method: 'DELETE' },
    'Impossible de supprimer le CV.'
  );
}
