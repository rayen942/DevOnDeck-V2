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

const { isOrganisationLoggedIn, clearAuthSession } = await import(
  '../src/features/auth/api/authSession.js'
);
const { fetchAvailableDevelopers, UnauthorizedDirectoryError } = await import(
  '../src/features/developers/api/developerDirectoryService.js'
);

function makeValidToken(role = 'ORGANISATION', sub = '42') {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({
      sub,
      role,
      exp: Math.floor(Date.now() / 1000) + 3600,
    }),
  ).toString('base64url');
  return `${header}.${payload}.signature`;
}

function setSession(role = 'ORGANISATION') {
  sessionStorage.setItem('authToken', makeValidToken(role));
  sessionStorage.setItem('authRole', role);
}

test.beforeEach(() => {
  clearAuthSession();
});

test('isOrganisationLoggedIn returns false when unauthenticated or developer role', () => {
  assert.equal(isOrganisationLoggedIn(), false);

  setSession('DEVELOPPEUR');
  assert.equal(isOrganisationLoggedIn(), false);

  setSession('ORGANISATION');
  assert.equal(isOrganisationLoggedIn(), true);
});

test('fetchAvailableDevelopers throws UnauthorizedDirectoryError when session is missing', async () => {
  await assert.rejects(
    () => fetchAvailableDevelopers({ page: 0, size: 10 }),
    UnauthorizedDirectoryError,
  );
});

test('fetchAvailableDevelopers returns paginated developer cards and handles page navigation', async () => {
  setSession('ORGANISATION');
  const requestedUrls = [];

  globalThis.fetch = async (url) => {
    requestedUrls.push(url);
    const isPageOne = url.includes('page=1');
    return new Response(
      JSON.stringify({
        content: isPageOne
          ? [
              {
                developerId: 3,
                profileId: 30,
                prenom: 'Ada',
                nom: 'Lovelace',
                title: 'Développeuse Backend',
                languages: ['Java', 'SQL'],
              },
            ]
          : [
              {
                developerId: 1,
                profileId: 10,
                prenom: 'Grace',
                nom: 'Hopper',
                title: 'Architecte Logiciel',
                languages: ['Python'],
              },
            ],
        page: isPageOne ? 1 : 0,
        size: 10,
        totalElements: 11,
        totalPages: 2,
        first: !isPageOne,
        last: isPageOne,
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );
  };

  const page0 = await fetchAvailableDevelopers({ page: 0, size: 10 });
  assert.equal(page0.content.length, 1);
  assert.equal(page0.content[0].prenom, 'Grace');
  assert.deepEqual(page0.content[0].languages, ['Python']);
  assert.equal(page0.first, true);
  assert.equal(page0.last, false);
  assert.equal(page0.totalElements, 11);

  const page1 = await fetchAvailableDevelopers({ page: 1, size: 10 });
  assert.equal(page1.page, 1);
  assert.equal(page1.content[0].prenom, 'Ada');
  assert.equal(page1.first, false);
  assert.equal(page1.last, true);
  assert.match(requestedUrls[0], /\/api\/developers\?page=0&size=10$/);
  assert.match(requestedUrls[1], /\/api\/developers\?page=1&size=10$/);
});

test('fetchAvailableDevelopers forwards q, languages, and frameworks query parameters', async () => {
  setSession('ORGANISATION');
  let capturedUrl = '';

  globalThis.fetch = async (url) => {
    capturedUrl = url;
    return new Response(
      JSON.stringify({
        content: [],
        page: 0,
        size: 12,
        totalElements: 0,
        totalPages: 0,
        first: true,
        last: true,
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );
  };

  await fetchAvailableDevelopers({
    q: '  java react  ',
    languages: ['Java', 'Python'],
    frameworks: ['React', 'Spring Boot'],
    page: 0,
    size: 12,
  });

  const parsed = new URL(capturedUrl);
  assert.equal(parsed.pathname, '/api/developers');
  assert.equal(parsed.searchParams.get('q'), 'java react');
  assert.equal(parsed.searchParams.get('languages'), 'Java,Python');
  assert.equal(parsed.searchParams.get('frameworks'), 'React,Spring Boot');
  assert.equal(parsed.searchParams.get('page'), '0');
  assert.equal(parsed.searchParams.get('size'), '12');
});

test('fetchAvailableDevelopers forwards offerId, sort and handles 403/404 offer errors', async () => {
  setSession('ORGANISATION');
  let capturedUrl = '';

  globalThis.fetch = async (url) => {
    capturedUrl = url;
    return new Response(
      JSON.stringify({
        content: [{ developerId: 1, profileId: 10, prenom: 'Ada', nom: 'Lovelace', title: 'Dev', languages: ['Java'], matchPercent: 75 }],
        page: 0,
        size: 12,
        totalElements: 1,
        totalPages: 1,
        first: true,
        last: true,
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );
  };

  const result = await fetchAvailableDevelopers({ offerId: '7', sort: 'match', page: 0, size: 12 });
  const parsed = new URL(capturedUrl);
  assert.equal(parsed.searchParams.get('offerId'), '7');
  assert.equal(parsed.searchParams.get('sort'), 'match');
  assert.equal(result.content[0].matchPercent, 75);

  globalThis.fetch = async () => new Response(null, { status: 403 });
  await assert.rejects(
    () => fetchAvailableDevelopers({ offerId: '7' }),
    { message: 'Vous n’avez pas accès à cette offre.' },
  );

  globalThis.fetch = async () => new Response(null, { status: 404 });
  await assert.rejects(
    () => fetchAvailableDevelopers({ offerId: '999' }),
    { message: 'Cette offre est introuvable.' },
  );
});

test('fetchAvailableDevelopers handles empty list response', async () => {
  setSession('ORGANISATION');
  globalThis.fetch = async () =>
    new Response(
      JSON.stringify({
        content: [],
        page: 0,
        size: 10,
        totalElements: 0,
        totalPages: 0,
        first: true,
        last: true,
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );

  const result = await fetchAvailableDevelopers({ page: 0, size: 10 });
  assert.deepEqual(result.content, []);
  assert.equal(result.totalElements, 0);
});

test('fetchAvailableDevelopers handles 401, 403, and network errors', async () => {
  setSession('ORGANISATION');

  globalThis.fetch = async () => new Response(null, { status: 401 });
  await assert.rejects(() => fetchAvailableDevelopers(), UnauthorizedDirectoryError);

  globalThis.fetch = async () => new Response(null, { status: 403 });
  await assert.rejects(
    () => fetchAvailableDevelopers(),
    { message: 'Accès réservé aux comptes organisation.' },
  );

  globalThis.fetch = async () => {
    throw new TypeError('Failed to fetch');
  };
  await assert.rejects(
    () => fetchAvailableDevelopers(),
    { message: 'Impossible de contacter le serveur. Vérifiez votre connexion et réessayez.' },
  );
});

test('fetchAvailableDevelopers works with frameworks only, libraries only, and both combined', async () => {
  setSession('ORGANISATION');
  const requestedUrls = [];

  globalThis.fetch = async (url) => {
    requestedUrls.push(url);
    return new Response(
      JSON.stringify({
        content: [],
        page: 0,
        size: 12,
        totalElements: 0,
        totalPages: 0,
        first: true,
        last: true,
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );
  };

  // Frameworks uniquement
  await fetchAvailableDevelopers({ frameworks: ['React', 'Spring Boot'], page: 0, size: 12 });
  assert.equal(new URL(requestedUrls[0]).searchParams.get('frameworks'), 'React,Spring Boot');

  // Bibliothèques uniquement
  await fetchAvailableDevelopers({ frameworks: ['Redux', 'Pandas'], page: 0, size: 12 });
  assert.equal(new URL(requestedUrls[1]).searchParams.get('frameworks'), 'Redux,Pandas');

  // Frameworks + Bibliothèques ensemble
  await fetchAvailableDevelopers({
    languages: ['TypeScript'],
    frameworks: ['React', 'Redux'],
    page: 0,
    size: 12,
  });
  const combinedParams = new URL(requestedUrls[2]).searchParams;
  assert.equal(combinedParams.get('languages'), 'TypeScript');
  assert.equal(combinedParams.get('frameworks'), 'React,Redux');
});

test('DEVELOPER_FRAMEWORK_OPTIONS and DEVELOPER_LIBRARY_OPTIONS are distinct with no duplicates', async () => {
  const { DEVELOPER_FRAMEWORK_OPTIONS, DEVELOPER_LIBRARY_OPTIONS } = await import(
    '../src/shared/data/developerFilterOptions.js'
  );
  const fwLower = DEVELOPER_FRAMEWORK_OPTIONS.map((x) => x.toLowerCase());
  const libLower = DEVELOPER_LIBRARY_OPTIONS.map((x) => x.toLowerCase());
  assert.equal(fwLower.length, new Set(fwLower).size);
  assert.equal(libLower.length, new Set(libLower).size);
  const overlap = DEVELOPER_FRAMEWORK_OPTIONS.filter((x) => libLower.includes(x.toLowerCase()));
  assert.deepEqual(overlap, []);
});
