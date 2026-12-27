import { apiRequest } from '../../../shared/api/apiClient.js';
import { getAuthSession } from '../../auth/api/authSession.js';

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

export function getProfile(id) {
  return apiRequest(`/api/profiles/${id}`, {
    fallbackMessage: 'Impossible de récupérer le profil.',
  });
}

export function createProfile({
  userId = 1,
  title,
  city,
  githubUrl,
  linkedinUrl,
  experienceYears,
}) {
  return apiRequest('/api/profiles', {
    method: 'POST',
    body: {
      userId,
      title,
      city: city || null,
      githubUrl: githubUrl || null,
      linkedinUrl: linkedinUrl || null,
      experienceYears: experienceYears ?? null,
    },
    fallbackMessage: 'Impossible de créer le profil.',
  });
}

export function updateProfile(id, { title, city, githubUrl, linkedinUrl, experienceYears }) {
  return apiRequest(`/api/profiles/${id}`, {
    method: 'PUT',
    body: {
      title,
      city: city || null,
      githubUrl: githubUrl || null,
      linkedinUrl: linkedinUrl || null,
      experienceYears: experienceYears ?? null,
    },
    fallbackMessage: 'Impossible de mettre à jour le profil.',
  });
}

export function getDeveloperAccount() {
  return apiRequest('/api/developers/me', {
    fallbackMessage: 'Impossible de récupérer vos informations personnelles.',
  });
}

export function updateDeveloperAccount({ prenom, nom }) {
  return apiRequest('/api/developers/me', {
    method: 'PUT',
    body: { prenom, nom },
    fallbackMessage: 'Impossible de mettre à jour vos informations personnelles.',
  });
}

export async function uploadProfileCv(profileId, file) {
  return apiRequest(
    `/api/profiles/${profileId}/cv?fileName=${encodeURIComponent(file.name)}`,
    {
      method: 'PUT',
      contentType: 'application/pdf',
      body: file,
      fallbackMessage: 'Impossible de téléverser le CV.',
    },
  );
}

export async function downloadProfileCv(profileId) {
  const response = await apiRequest(`/api/profiles/${profileId}/cv`, {
    method: 'GET',
    rawResponse: true,
    fallbackMessage: 'Impossible de télécharger le CV.',
  });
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
  await apiRequest(`/api/profiles/${profileId}/cv`, {
    method: 'DELETE',
    fallbackMessage: 'Impossible de supprimer le CV.',
  });
}
