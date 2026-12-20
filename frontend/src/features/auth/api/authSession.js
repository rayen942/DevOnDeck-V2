function decodeToken(token) {
  try {
    const encodedPayload = token.split('.')[1];
    const base64 = encodedPayload
      .replace(/-/g, '+')
      .replace(/_/g, '/')
      .padEnd(Math.ceil(encodedPayload.length / 4) * 4, '=');
    const bytes = Uint8Array.from(atob(base64), (character) => character.charCodeAt(0));
    return JSON.parse(new TextDecoder().decode(bytes));
  } catch {
    return null;
  }
}

function readItem(key) {
  return sessionStorage.getItem(key) ?? localStorage.getItem(key);
}

export function clearAuthSession() {
  ['authToken', 'authRole'].forEach((key) => {
    sessionStorage.removeItem(key);
    localStorage.removeItem(key);
  });
}

/** ST-35 à ST-45 : renvoie la session si le JWT n’est pas expiré, sinon null. */
export function getAuthSession() {
  const token = readItem('authToken');
  const role = readItem('authRole');
  if (!token || !role) return null;

  const claims = decodeToken(token);
  if (!claims?.exp || claims.exp * 1000 <= Date.now()) {
    clearAuthSession();
    return null;
  }
  const userId = Number(claims.sub);
  return { token, role, userId: Number.isNaN(userId) ? null : userId };
}

export function isOrganisationLoggedIn() {
  // ST-35 à ST-45 : vérifie que la session active porte le rôle organisation.
  return getAuthSession()?.role === 'ORGANISATION';
}
