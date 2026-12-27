import { apiRequest } from '../../../shared/api/apiClient.js';

export class UnauthorizedDirectoryError extends Error {
  constructor(message = 'Votre session a expiré. Veuillez vous reconnecter.') {
    super(message);
    this.name = 'UnauthorizedDirectoryError';
  }
}

export async function fetchAvailableDevelopers({
  q = '',
  languages = [],
  frameworks = [],
  offerId = null,
  sort = '',
  page = 0,
  size = 12,
  signal,
} = {}) {
  const params = new URLSearchParams({
    page: String(page),
    size: String(size),
  });

  const trimmedQuery = typeof q === 'string' ? q.trim() : '';
  if (trimmedQuery) {
    params.set('q', trimmedQuery);
  }
  if (Array.isArray(languages) && languages.length > 0) {
    params.set('languages', languages.join(','));
  }
  if (Array.isArray(frameworks) && frameworks.length > 0) {
    params.set('frameworks', frameworks.join(','));
  }
  if (offerId !== null && offerId !== undefined && String(offerId).trim() !== '') {
    params.set('offerId', String(offerId));
    if (sort === 'match' || sort === 'default') {
      params.set('sort', sort);
    }
  }

  const payload = await apiRequest(`/api/developers?${params.toString()}`, {
    signal,
    networkErrorMessage: 'Impossible de contacter le serveur. Vérifiez votre connexion et réessayez.',
    fallbackMessage: 'Impossible de charger la liste des développeurs.',
    onUnauthorized: () => new UnauthorizedDirectoryError(),
    onErrorStatus: (status, body) => {
      if (status === 403) {
        return offerId
          ? body?.message || 'Vous n’avez pas accès à cette offre.'
          : 'Accès réservé aux comptes organisation.';
      }
      if (status === 404) {
        return body?.message || 'Cette offre est introuvable.';
      }
      return null;
    },
  });

  return {
    content: Array.isArray(payload?.content) ? payload.content : [],
    page: typeof payload?.page === 'number' ? payload.page : page,
    size: typeof payload?.size === 'number' ? payload.size : size,
    totalElements: typeof payload?.totalElements === 'number' ? payload.totalElements : 0,
    totalPages: typeof payload?.totalPages === 'number' ? payload.totalPages : 0,
    first: Boolean(payload?.first),
    last: payload?.last ?? true,
  };
}
