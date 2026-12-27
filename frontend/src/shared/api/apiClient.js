import { getAuthSession } from '../../features/auth/api/authSession.js';

export function getApiBaseUrl() {
  return (
    import.meta.env?.VITE_API_BASE_URL ??
    import.meta.env?.VITE_API_URL ??
    'http://localhost:8080'
  ).replace(/\/$/, '');
}

export class ApiError extends Error {
  constructor(message, { status = 0, payload = null } = {}) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.payload = payload;
  }
}

export class UnauthorizedError extends ApiError {
  constructor(message = 'Votre session a expiré. Veuillez vous reconnecter.') {
    super(message, { status: 401 });
    this.name = 'UnauthorizedError';
  }
}

function isJsonContentType(response) {
  return Boolean(response.headers?.get('content-type')?.includes('json'));
}

async function parseJsonSafe(response, { throwOnOkParseError = false } = {}) {
  if (!isJsonContentType(response)) return null;
  try {
    return await response.json();
  } catch {
    if (throwOnOkParseError && response.ok) {
      throw new ApiError('Le serveur a renvoyé une réponse invalide.', {
        status: response.status,
      });
    }
    return null;
  }
}

export async function apiRequest(
  path,
  {
    method = 'GET',
    body,
    contentType,
    headers = {},
    signal,
    auth = true,
    token,
    requiredRole,
    roleMessage,
    unauthorizedMessage = 'Votre session a expiré. Veuillez vous reconnecter.',
    networkErrorMessage = 'Impossible de contacter le serveur. Vérifiez que le backend est démarré.',
    fallbackMessage = 'Une erreur est survenue.',
    preferFieldError = false,
    rawResponse = false,
    throwOnOkParseError = false,
    onUnauthorized,
    onErrorStatus,
  } = {},
) {
  let activeToken = token ?? null;

  if (auth && !activeToken) {
    const session = getAuthSession();
    if (!session?.token || (requiredRole && session.role !== requiredRole)) {
      if (requiredRole && roleMessage) {
        throw new Error(roleMessage);
      }
      if (onUnauthorized) throw onUnauthorized();
      throw new UnauthorizedError(unauthorizedMessage);
    }
    activeToken = session.token;
  }

  const isPlainObjectBody =
    body !== undefined &&
    body !== null &&
    typeof body === 'object' &&
    !(body instanceof Blob) &&
    !(body instanceof ArrayBuffer) &&
    !(body instanceof FormData) &&
    typeof body !== 'string';

  const requestHeaders = {
    ...(activeToken ? { Authorization: `Bearer ${activeToken}` } : {}),
    ...(contentType
      ? { 'Content-Type': contentType }
      : isPlainObjectBody || typeof body === 'string'
        ? { 'Content-Type': 'application/json' }
        : {}),
    ...headers,
  };

  let response;
  try {
    response = await fetch(`${getApiBaseUrl()}${path}`, {
      method,
      signal,
      headers: requestHeaders,
      ...(body !== undefined && body !== null
        ? { body: isPlainObjectBody ? JSON.stringify(body) : body }
        : {}),
    });
  } catch (error) {
    if (signal?.aborted || error?.name === 'AbortError') {
      throw error;
    }
    throw new Error(networkErrorMessage);
  }

  if (response.status === 401 && onUnauthorized) {
    throw onUnauthorized();
  }

  if (rawResponse && response.ok) {
    return response;
  }

  const payload = await parseJsonSafe(response, { throwOnOkParseError });

  if (!response.ok) {
    if (onErrorStatus) {
      const customMessage = onErrorStatus(response.status, payload);
      if (customMessage) {
        throw new ApiError(customMessage, { status: response.status, payload });
      }
    }
    const firstFieldError =
      preferFieldError && payload?.fields ? Object.values(payload.fields)[0] : null;
    const message =
      firstFieldError || payload?.message || payload?.detail || fallbackMessage;
    throw new ApiError(message, { status: response.status, payload });
  }

  return payload;
}
