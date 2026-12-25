import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

export const NOTIFICATIONS_UPDATED_EVENT = 'devondeck:notifications-updated';

async function request(path, { method = 'GET', signal } = {}) {
  const session = getAuthSession();
  if (!session || session.role !== 'DEVELOPPEUR') {
    throw new Error('Connectez-vous avec un compte développeur pour consulter vos notifications.');
  }

  let response;
  try {
    response = await fetch(`${apiBaseUrl}${path}`, {
      method,
      signal,
      headers: { Authorization: `Bearer ${session.token}` },
    });
  } catch {
    if (signal?.aborted) throw new DOMException('The request was aborted.', 'AbortError');
    throw new Error('Impossible de contacter le serveur. Vérifiez que le backend est démarré.');
  }

  let result = null;
  if (response.headers.get('content-type')?.includes('application/json')) {
    try {
      result = await response.json();
    } catch {
      result = null;
    }
  }

  if (!response.ok) {
    throw new Error(
      result?.message || result?.detail || 'Impossible de charger vos notifications.',
    );
  }

  return result;
}

export function getNotifications({ signal } = {}) {
  return request('/api/notifications', { signal });
}

export async function markNotificationAsRead(notificationId) {
  const notification = await request(`/api/notifications/${notificationId}/read`, {
    method: 'PUT',
  });
  window.dispatchEvent(new Event(NOTIFICATIONS_UPDATED_EVENT));
  return notification;
}
