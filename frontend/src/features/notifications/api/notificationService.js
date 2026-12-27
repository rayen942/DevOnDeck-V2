import { apiRequest } from '../../../shared/api/apiClient.js';

export const NOTIFICATIONS_UPDATED_EVENT = 'devondeck:notifications-updated';

export function getNotifications({ signal } = {}) {
  return apiRequest('/api/notifications', {
    signal,
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter vos notifications.',
    fallbackMessage: 'Impossible de charger vos notifications.',
  });
}

export async function markNotificationAsRead(notificationId) {
  const notification = await apiRequest(`/api/notifications/${notificationId}/read`, {
    method: 'PUT',
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter vos notifications.',
    fallbackMessage: 'Impossible de charger vos notifications.',
  });
  window.dispatchEvent(new Event(NOTIFICATIONS_UPDATED_EVENT));
  return notification;
}
