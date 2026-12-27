import { apiRequest } from '../../../shared/api/apiClient.js';

function organisationApplicationsRequest(path, options = {}) {
  return apiRequest(`/api/organisation/applications${path}`, {
    ...options,
    requiredRole: 'ORGANISATION',
    roleMessage: 'Connectez-vous avec un compte organisation pour consulter les candidatures.',
    throwOnOkParseError: true,
    fallbackMessage: 'Impossible de traiter la candidature.',
  });
}

export function getOrganisationApplications({ signal } = {}) {
  return organisationApplicationsRequest('', { signal });
}

export async function getPendingOrganisationApplicationCount({ signal } = {}) {
  const count = await organisationApplicationsRequest('/pending-count', { signal });
  if (!Number.isInteger(count) || count < 0) {
    throw new Error('Le serveur a renvoyé un nombre de candidatures invalide.');
  }
  return count;
}

export function updateOrganisationApplicationStatus(id, status) {
  return organisationApplicationsRequest(`/${id}/status`, {
    method: 'PUT',
    body: { status },
  });
}
