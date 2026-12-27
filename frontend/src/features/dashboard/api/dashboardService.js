import { apiRequest } from '../../../shared/api/apiClient.js';
import { getAuthSession } from '../../auth/api/authSession.js';

export function getDashboardStats({ signal } = {}) {
  const session = getAuthSession();
  if (!session) {
    throw new Error('Votre session a expiré. Veuillez vous reconnecter.');
  }

  if (session.role === 'ORGANISATION') {
    return apiRequest('/api/organization/dashboard', {
      signal,
      token: session.token,
      fallbackMessage: 'Impossible de charger le tableau de bord.',
    });
  }
  if (session.role === 'DEVELOPPEUR') {
    return apiRequest('/api/developer/dashboard', {
      signal,
      token: session.token,
      fallbackMessage: 'Impossible de charger le tableau de bord.',
    });
  }
  throw new Error('Votre rôle ne permet pas de consulter un tableau de bord.');
}
