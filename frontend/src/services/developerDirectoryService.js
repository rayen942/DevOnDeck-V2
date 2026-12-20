import { getAuthSession } from '../features/auth/api/authSession.js';

const apiBaseUrl = (
  import.meta.env?.VITE_API_BASE_URL ??
  import.meta.env?.VITE_API_URL ??
  'http://localhost:8080'
).replace(/\/$/, '');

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
  const session = getAuthSession();
  if (!session?.token) {
    throw new UnauthorizedDirectoryError();
  }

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

  let response;
  try {
    response = await fetch(`${apiBaseUrl}/api/developers?${params.toString()}`, {
      method: 'GET',
      signal,
      headers: {
        Authorization: `Bearer ${session.token}`,
      },
    });
  } catch (error) {
    if (signal?.aborted || error?.name === 'AbortError') {
      throw error;
    }
    throw new Error('Impossible de contacter le serveur. Vérifiez votre connexion et réessayez.');
  }

  if (response.status === 401) {
    throw new UnauthorizedDirectoryError();
  }

  let payload = null;
  if (response.headers.get('content-type')?.includes('json')) {
    try {
      payload = await response.json();
    } catch {
      payload = null;
    }
  }

  if (response.status === 403) {
    throw new Error(
      offerId
        ? payload?.message || 'Vous n’avez pas accès à cette offre.'
        : 'Accès réservé aux comptes organisation.',
    );
  }

  if (response.status === 404) {
    throw new Error(payload?.message || 'Cette offre est introuvable.');
  }

  if (!response.ok) {
    throw new Error(payload?.message || 'Impossible de charger la liste des développeurs.');
  }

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
