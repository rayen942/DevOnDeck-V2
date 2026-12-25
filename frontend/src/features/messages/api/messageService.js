import { getAuthSession } from '../../auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env.VITE_API_BASE_URL ??
  import.meta.env.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

async function request(path, { method, body, signal, session, fallbackMessage }) {
  let response;
  try {
    response = await fetch(`${apiBaseUrl}${path}`, {
      method,
      signal,
      headers: {
        Authorization: `Bearer ${session.token}`,
        ...(body ? { 'Content-Type': 'application/json' } : {}),
      },
      ...(body ? { body: JSON.stringify(body) } : {}),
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
      result?.message || result?.detail || fallbackMessage,
    );
  }

  return result;
}

export function sendMessage({ recipientDeveloperId, content }) {
  const session = getAuthSession();
  if (!session || session.role !== 'ORGANISATION') {
    throw new Error('Connectez-vous avec un compte organisation pour contacter un candidat.');
  }
  return request('/api/messages', {
    method: 'POST',
    body: { recipientDeveloperId, content },
    session,
    fallbackMessage: 'Votre message n’a pas pu être envoyé.',
  });
}

export function getReceivedMessages({ signal } = {}) {
  const session = getAuthSession();
  if (!session || session.role !== 'DEVELOPPEUR') {
    throw new Error('Connectez-vous avec un compte développeur pour consulter vos messages.');
  }
  return request('/api/messages/received', {
    method: 'GET',
    signal,
    session,
    fallbackMessage: 'Impossible de charger vos messages.',
  });
}

export function markMessageAsRead(messageId) {
  const session = getAuthSession();
  if (!session || session.role !== 'DEVELOPPEUR') {
    throw new Error('Connectez-vous avec un compte développeur pour consulter vos messages.');
  }
  return request(`/api/messages/${messageId}/read`, {
    method: 'PUT',
    session,
    fallbackMessage: 'Impossible de marquer ce message comme lu.',
  });
}
