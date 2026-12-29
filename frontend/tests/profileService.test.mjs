import test from 'node:test';
import assert from 'node:assert/strict';

function createMemoryStorage() {
  const store = new Map();
  return {
    getItem: (key) => (store.has(key) ? store.get(key) : null),
    setItem: (key, value) => store.set(key, String(value)),
    removeItem: (key) => store.delete(key),
  };
}

globalThis.sessionStorage = createMemoryStorage();
globalThis.localStorage = createMemoryStorage();

const { clearAuthSession } = await import('../src/features/auth/api/authSession.js');
const { downloadProfileCv } = await import('../src/features/profile/api/profileService.js');

function setDeveloperSession() {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({ sub: '10', role: 'DEVELOPPEUR', exp: Math.floor(Date.now() / 1000) + 3600 }),
  ).toString('base64url');
  sessionStorage.setItem('authToken', `${header}.${payload}.signature`);
  sessionStorage.setItem('authRole', 'DEVELOPPEUR');
}

test.beforeEach(() => {
  clearAuthSession();
});

test('downloadProfileCv returns the PDF blob and decoded UTF-8 filename', async () => {
  setDeveloperSession();
  let requestedUrl = '';

  globalThis.fetch = async (url) => {
    requestedUrl = url;
    return new Response(new Blob(['pdf content'], { type: 'application/pdf' }), {
      status: 200,
      headers: {
        'content-type': 'application/pdf',
        'content-disposition': "attachment; filename=\"CV.pdf\"; filename*=UTF-8''CV%20%C3%A9t%C3%A9.pdf",
      },
    });
  };

  const result = await downloadProfileCv(25);

  assert.equal(requestedUrl, 'http://localhost:8080/api/profiles/25/cv');
  assert.equal(result.fileName, 'CV été.pdf');
  assert.equal(await result.blob.text(), 'pdf content');
});
