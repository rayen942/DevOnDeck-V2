import test from 'node:test';
import assert from 'node:assert/strict';
import {
  contactDeveloperDialogReducer,
  createContactMessagePayload,
  createInitialContactDeveloperDialogState,
} from '../src/features/messages/components/contactDeveloperDialogState.js';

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
const { sendMessage } = await import('../src/features/messages/api/messageService.js');

function setOrganisationSession() {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({
      sub: '42',
      role: 'ORGANISATION',
      exp: Math.floor(Date.now() / 1000) + 3600,
    }),
  ).toString('base64url');
  sessionStorage.setItem('authToken', `${header}.${payload}.signature`);
  sessionStorage.setItem('authRole', 'ORGANISATION');
}

test('resets the dialog and sends successive messages to the currently selected candidate', async () => {
  clearAuthSession();
  setOrganisationSession();
  const requests = [];
  globalThis.fetch = async (url, options) => {
    requests.push({ url, method: options.method, body: JSON.parse(options.body) });
    return new Response(JSON.stringify({ id: requests.length }), {
      status: 201,
      headers: { 'content-type': 'application/json' },
    });
  };

  let state = createInitialContactDeveloperDialogState();
  state = contactDeveloperDialogReducer(state, {
    type: 'candidateChanged',
    developerId: 101,
  });
  state = contactDeveloperDialogReducer(state, {
    type: 'contentChanged',
    content: 'Bonjour candidat A',
  });
  await sendMessage(createContactMessagePayload(101, state.content));
  state = contactDeveloperDialogReducer(state, { type: 'sent' });

  assert.equal(state.content, '');
  assert.ok(state.success);

  state = contactDeveloperDialogReducer(state, {
    type: 'candidateChanged',
    developerId: 202,
  });
  assert.deepEqual(state, createInitialContactDeveloperDialogState());
  state = contactDeveloperDialogReducer(state, {
    type: 'contentChanged',
    content: 'Bonjour candidate B',
  });
  await sendMessage(createContactMessagePayload(202, state.content));

  assert.deepEqual(
    requests.map(({ method, body }) => ({ method, body })),
    [
      {
        method: 'POST',
        body: { recipientDeveloperId: 101, content: 'Bonjour candidat A' },
      },
      {
        method: 'POST',
        body: { recipientDeveloperId: 202, content: 'Bonjour candidate B' },
      },
    ],
  );
});

test('keeps a failed message editable for retry', () => {
  let state = createInitialContactDeveloperDialogState();
  state = contactDeveloperDialogReducer(state, {
    type: 'contentChanged',
    content: 'À réessayer',
  });
  state = contactDeveloperDialogReducer(state, { type: 'sending' });
  state = contactDeveloperDialogReducer(state, {
    type: 'failed',
    error: 'Erreur réseau',
  });

  assert.equal(state.content, 'À réessayer');
  assert.equal(state.loading, false);
  assert.equal(state.error, 'Erreur réseau');
});
