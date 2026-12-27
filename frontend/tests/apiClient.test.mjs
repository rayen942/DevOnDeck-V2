import test from 'node:test';
import assert from 'node:assert/strict';

function createMemoryStorage() {
  const store = new Map();
  return {
    getItem: (key) => (store.has(key) ? store.get(key) : null),
    setItem: (key, value) => store.set(key, String(value)),
    removeItem: (key) => store.delete(key),
    clear: () => store.clear(),
  };
}

globalThis.sessionStorage = createMemoryStorage();
globalThis.localStorage = createMemoryStorage();

const { clearAuthSession } = await import('../src/features/auth/api/authSession.js');
const { ApiError, UnauthorizedError, apiRequest } = await import(
  '../src/shared/api/apiClient.js'
);

function setSession(role = 'DEVELOPPEUR') {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({ sub: '10', role, exp: Math.floor(Date.now() / 1000) + 3600 }),
  ).toString('base64url');
  sessionStorage.setItem('authToken', `${header}.${payload}.signature`);
  sessionStorage.setItem('authRole', role);
}

test.beforeEach(() => {
  clearAuthSession();
});

test('apiRequest throws UnauthorizedError when auth is required and session is missing', async () => {
  await assert.rejects(() => apiRequest('/api/test'), UnauthorizedError);
});

test('apiRequest enforces requiredRole before calling fetch', async () => {
  setSession('DEVELOPPEUR');
  let called = false;
  globalThis.fetch = async () => {
    called = true;
    return new Response('{}', { status: 200 });
  };

  await assert.rejects(
    () =>
      apiRequest('/api/organisation/applications', {
        requiredRole: 'ORGANISATION',
        roleMessage: 'Réservé aux organisations.',
      }),
    { message: 'Réservé aux organisations.' },
  );
  assert.equal(called, false);
});

test('apiRequest sends Authorization and JSON Content-Type and parses response', async () => {
  setSession('ORGANISATION');
  let capturedOptions = null;

  globalThis.fetch = async (_url, options) => {
    capturedOptions = options;
    return new Response(JSON.stringify({ ok: true }), {
      status: 200,
      headers: { 'content-type': 'application/json' },
    });
  };

  const result = await apiRequest('/api/items', { method: 'POST', body: { name: 'Demo' } });
  assert.deepEqual(result, { ok: true });
  assert.equal(capturedOptions.headers['Content-Type'], 'application/json');
  assert.match(capturedOptions.headers.Authorization, /^Bearer /);
  assert.equal(capturedOptions.body, JSON.stringify({ name: 'Demo' }));
});

test('apiRequest prefers field validation error when preferFieldError is true', async () => {
  setSession('ORGANISATION');
  globalThis.fetch = async () =>
    new Response(
      JSON.stringify({ message: 'Requête invalide', fields: { title: 'Titre requis.' } }),
      { status: 400, headers: { 'content-type': 'application/json' } },
    );

  await assert.rejects(
    () => apiRequest('/api/organisation/offres', { preferFieldError: true }),
    (error) => error instanceof ApiError && error.status === 400 && error.message === 'Titre requis.',
  );
});
