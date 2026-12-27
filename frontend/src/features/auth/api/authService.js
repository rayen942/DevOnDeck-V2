import { apiRequest } from '../../../shared/api/apiClient.js';
import { clearAuthSession, getAuthSession } from './authSession.js';

function postJson(path, payload, fallbackMessage, token) {
  return apiRequest(path, {
    method: 'POST',
    auth: false,
    token,
    body: payload,
    networkErrorMessage: 'Impossible de contacter le serveur.',
    fallbackMessage,
  });
}

export async function refreshAuthSession() {
  const session = getAuthSession();
  if (!session) throw new Error('Votre session a expiré. Veuillez vous reconnecter.');
  return postJson('/api/auth/refresh', null, 'Impossible de renouveler la session.', session.token);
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

export function loginDeveloppeur({ email, password }) {
  return postJson('/api/developers/login', { email, password }, 'Connexion impossible.');
}

export function signupDeveloppeur({ prenom, nom, title, city, email, password, terms }) {
  return postJson(
    '/api/developers/register',
    { prenom, nom, title, city, email, password, terms },
    'Impossible de créer le compte.',
  );
}

export function loginOrganisation({ email, password }) {
  return postJson('/api/organisations/login', { email, password }, 'Connexion impossible.');
}

export function signupOrganisation({
  raisonSociale,
  secteur,
  ville,
  siteWeb,
  email,
  password,
  confirmation,
  terms,
}) {
  return postJson(
    '/api/organisations/register',
    {
      raisonSociale,
      secteur,
      ville,
      siteWeb,
      email,
      password,
      confirmation,
      terms,
    },
    'Impossible de créer le compte organisation.',
  );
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
