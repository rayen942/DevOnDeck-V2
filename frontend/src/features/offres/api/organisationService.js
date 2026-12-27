import { apiRequest } from '../../../shared/api/apiClient.js';

export function getOrganisationSession({ signal } = {}) {
  return apiRequest('/api/organisation/session', {
    signal,
    preferFieldError: true,
    fallbackMessage: 'Impossible de charger le profil organisation.',
  });
}

export function updateOrganisationProfile(profile) {
  return apiRequest('/api/organisation/session', {
    method: 'PUT',
    body: profile,
    preferFieldError: true,
    fallbackMessage: 'Impossible de charger le profil organisation.',
  });
}
