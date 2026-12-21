import test from 'node:test';
import assert from 'node:assert/strict';
import { login, loginDeveloppeur, loginOrganisation } from '../src/features/auth/api/authService.js';

function installFetchMock() {
  const requests = [];
  globalThis.fetch = async (url, options) => {
    requests.push({ url, options });
    return new Response(JSON.stringify({ role: 'test' }), {
      status: 200,
      headers: { 'content-type': 'application/json' },
    });
  };
  return requests;
}

test('login uses the role-specific endpoint for both account types', async () => {
  const requests = installFetchMock();

  await login({ email: 'dev@example.com', password: 'dev-pass', role: 'DEVELOPPEUR' });
  await login({ email: 'org@example.com', password: 'org-pass', role: 'ORGANISATION' });

  assert.equal(requests[0].url, 'http://localhost:8080/api/developers/login');
  assert.equal(requests[1].url, 'http://localhost:8080/api/organisations/login');
  assert.deepEqual(JSON.parse(requests[0].options.body), {
    email: 'dev@example.com',
    password: 'dev-pass',
  });
  assert.deepEqual(JSON.parse(requests[1].options.body), {
    email: 'org@example.com',
    password: 'org-pass',
  });
});

test('role-specific login wrappers remain compatible with signup flows', async () => {
  const requests = installFetchMock();

  await loginDeveloppeur({ email: 'dev@example.com', password: 'dev-pass' });
  await loginOrganisation({ email: 'org@example.com', password: 'org-pass' });

  assert.equal(requests[0].url, 'http://localhost:8080/api/developers/login');
  assert.equal(requests[1].url, 'http://localhost:8080/api/organisations/login');
});

test('login rejects an unsupported role without making an API request', async () => {
  const requests = installFetchMock();

  await assert.rejects(
    () => login({ email: 'user@example.com', password: 'pass', role: 'UNKNOWN' }),
    { message: 'Rôle de connexion invalide.' },
  );
  assert.equal(requests.length, 0);
});
