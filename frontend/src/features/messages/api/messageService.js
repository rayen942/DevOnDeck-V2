import { apiRequest } from '../../../shared/api/apiClient.js';

export function sendMessage({ recipientDeveloperId, content }) {
  return apiRequest('/api/messages', {
    method: 'POST',
    body: { recipientDeveloperId, content },
    requiredRole: 'ORGANISATION',
    roleMessage: 'Connectez-vous avec un compte organisation pour contacter un candidat.',
    fallbackMessage: 'Votre message n’a pas pu être envoyé.',
  });
}

export function getReceivedMessages({ signal } = {}) {
  return apiRequest('/api/messages/received', {
    method: 'GET',
    signal,
    requiredRole: 'DEVELOPPEUR',
    roleMessage: 'Connectez-vous avec un compte développeur pour consulter vos messages.',
    fallbackMessage: 'Impossible de charger vos messages.',
  });
}
