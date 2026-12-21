import { clearAuthSession, getAuthSession } from './authSession.js';

const apiBaseUrl = (import.meta.env?.VITE_API_BASE_URL ?? 'http://localhost:8080').replace(/\/$/, '');

// US-04 à US-06 : centralise les requêtes d’authentification et leurs erreurs HTTP.
async function postJson(path, payload, fallbackMessage, token) {
  let response;
  try {
    response = await fetch(`${apiBaseUrl}${path}`, {
      method: 'POST',
      headers: {
        ...(payload !== null ? { 'Content-Type': 'application/json' } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      ...(payload !== null ? { body: JSON.stringify(payload) } : {}),
    });
  } catch {
    throw new Error('Impossible de contacter le serveur.');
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
    throw new Error(result?.message || fallbackMessage);
  }

  return result;
}

export async function refreshAuthSession() {
  const session = getAuthSession();
  if (!session) throw new Error('Votre session a expiré. Veuillez vous reconnecter.');
  return postJson(
    '/api/auth/refresh',
    null,
    'Impossible de renouveler la session.',
    session.token
  );
}

export async function logoutAuthSession() {
  // ST-46 à ST-52 : demande la révocation côté API avant d’effacer les données locales.
  const session = getAuthSession();
  if (!session) {
    clearAuthSession();
    return;
  }

  await postJson('/api/auth/logout', null, 'Impossible de confirmer la déconnexion.', session.token);
  clearAuthSession();
}

export async function login({ email, password, role }) {
  const endpoint =
    role === 'DEVELOPPEUR'
      ? '/api/developers/login'
      : role === 'ORGANISATION'
        ? '/api/organisations/login'
        : null;

  if (!endpoint) {
    throw new Error('Rôle de connexion invalide.');
  }

  return postJson(endpoint, { email, password }, 'Connexion impossible.');
}

export async function loginDeveloppeur(credentials) {
  return login({ ...credentials, role: 'DEVELOPPEUR' });
}

export async function signupDeveloppeur({ prenom, nom, title, city, email, password, terms }) {
  return postJson(
    '/api/developers/register',
    { prenom, nom, title, city, email, password, terms },
    'Impossible de créer le compte.'
  );
}

export async function loginOrganisation(credentials) {
  // ST-27 à ST-34 : transmet les identifiants de l’organisation à l’API.
  return login({ ...credentials, role: 'ORGANISATION' });
}

export async function signupOrganisation({
  raisonSociale,
  secteur,
  ville,
  siteWeb,
  email,
  password,
  confirmation,
  terms,
}) {
  return postJson('/api/organisations/register', {
    raisonSociale,
    secteur,
    ville,
    siteWeb,
    email,
    password,
    confirmation,
    terms,
  }, 'Impossible de créer le compte organisation.');
}

export function persistAuthSession({ token, role }, remember) {
  // ST-35 à ST-45 : stocke le JWT et le rôle dans le stockage choisi par l’utilisateur.
  if (!token || !role) {
    throw new Error('La réponse de connexion est incomplète.');
  }

  const storage = remember ? localStorage : sessionStorage;
  const otherStorage = remember ? sessionStorage : localStorage;
  otherStorage.removeItem('authToken');
  otherStorage.removeItem('authRole');
  storage.setItem('authToken', token);
  storage.setItem('authRole', role);
}

export function persistRefreshedAuthSession(session) {
  const remember = localStorage.getItem('authToken') !== null;
  persistAuthSession(session, remember);
}
