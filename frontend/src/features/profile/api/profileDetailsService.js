import { apiRequest } from '../../../shared/api/apiClient.js';

// ─── Langages ────────────────────────────────────────────────────────────────

export async function getLanguages(profileId) {
  const data = await apiRequest(`/api/profiles/${profileId}/languages`, {
    fallbackMessage: 'Impossible de récupérer les langages.',
  });
  return data?.languages ?? [];
}

export async function updateLanguages(profileId, languages) {
  const data = await apiRequest(`/api/profiles/${profileId}/languages`, {
    method: 'PUT',
    body: { languages },
    fallbackMessage: 'Impossible de mettre à jour les langages.',
  });
  return data?.languages ?? languages;
}

// ─── Compétences ─────────────────────────────────────────────────────────────

export function getSkills(profileId) {
  return apiRequest(`/api/profiles/${profileId}/skills`, {
    fallbackMessage: 'Impossible de récupérer les compétences.',
  });
}

export function addSkill(profileId, { name, type }) {
  return apiRequest(`/api/profiles/${profileId}/skills`, {
    method: 'PUT',
    body: { name, type },
    fallbackMessage: "Impossible d'ajouter la compétence.",
  });
}

export function removeSkill(profileId, skillId) {
  return apiRequest(`/api/profiles/${profileId}/skills/${skillId}`, {
    method: 'DELETE',
    fallbackMessage: 'Impossible de supprimer la compétence.',
  });
}

// ─── Biographie ──────────────────────────────────────────────────────────────

export async function getBio(profileId) {
  const data = await apiRequest(`/api/profiles/${profileId}/bio`, {
    fallbackMessage: 'Impossible de récupérer la biographie.',
  });
  return data?.bio ?? '';
}

export function updateBio(profileId, bio) {
  return apiRequest(`/api/profiles/${profileId}/bio`, {
    method: 'PUT',
    body: { bio },
    fallbackMessage: "Impossible d'enregistrer la biographie.",
  });
}
