import { clearAuthSession, getAuthSession } from './authSession.js';

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:8080').replace(/\/$/, '');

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
  const session = getAuthSession();
  if (!session) {
    clearAuthSession();
    return;
  }

  await postJson('/api/auth/logout', null, 'Impossible de confirmer la déconnexion.', session.token);
  clearAuthSession();
}

export async function loginDeveloppeur({ email, password }) {
  return postJson('/api/developers/login', { email, password }, 'Connexion impossible.');
}

export async function signupDeveloppeur({ prenom, nom, title, city, email, password, terms }) {
  return postJson(
    '/api/developers/register',
    { prenom, nom, title, city, email, password, terms },
    'Impossible de créer le compte.'
  );
}

export async function loginOrganisation({ email, password }) {
  return postJson('/api/organisations/login', { email, password }, 'Connexion impossible.');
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
