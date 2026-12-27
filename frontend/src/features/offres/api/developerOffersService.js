import { apiRequest } from '../../../shared/api/apiClient.js';

export function getDeveloperOffers({ signal } = {}) {
  return apiRequest('/api/developer/offers', {
    signal,
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter les offres.',
    fallbackMessage: 'Impossible de charger les offres.',
  });
}
