import { apiRequest } from '../../../shared/api/apiClient.js';

export function getApplications({ signal } = {}) {
  return apiRequest('/api/developer/applications', {
    signal,
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter vos candidatures.',
    fallbackMessage: 'Impossible de charger vos candidatures.',
  });
}

export function applyToOffer(jobOfferId) {
  return apiRequest('/api/developer/applications', {
    method: 'POST',
    body: { jobOfferId },
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter vos candidatures.',
    fallbackMessage: 'Impossible de charger vos candidatures.',
  });
}
