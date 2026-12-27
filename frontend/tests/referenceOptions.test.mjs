import test from 'node:test';
import assert from 'node:assert/strict';

const { fetchReferenceOptions } = await import(
  '../src/shared/api/referenceOptionsService.js'
);
const {
  DEVELOPER_FRAMEWORK_OPTIONS,
  DEVELOPER_LANGUAGE_OPTIONS,
  DEVELOPER_LIBRARY_OPTIONS,
} = await import('../src/shared/data/developerFilterOptions.js');

test('fetchReferenceOptions returns API payload when endpoint responds', async () => {
  globalThis.fetch = async (url) => {
    assert.match(url, /\/api\/reference-options$/);
    return new Response(
      JSON.stringify({
        organisationSectors: ['FinTech'],
        tunisianCities: ['Tunis'],
        languages: ['Java'],
        frameworks: ['Spring Boot'],
        libraries: ['Redux'],
        offerSkillSuggestions: ['Java', 'Spring Boot', 'Redux'],
      }),
      { status: 200, headers: { 'content-type': 'application/json' } },
    );
  };

  const options = await fetchReferenceOptions();
  assert.deepEqual(options.frameworks, ['Spring Boot']);
  assert.deepEqual(options.libraries, ['Redux']);
  assert.deepEqual(options.languages, ['Java']);
});

test('fetchReferenceOptions falls back cleanly to local lists on network error', async () => {
  globalThis.fetch = async () => {
    throw new TypeError('Failed to fetch');
  };

  const options = await fetchReferenceOptions();
  assert.deepEqual(options.languages, DEVELOPER_LANGUAGE_OPTIONS);
  assert.deepEqual(options.frameworks, DEVELOPER_FRAMEWORK_OPTIONS);
  assert.deepEqual(options.libraries, DEVELOPER_LIBRARY_OPTIONS);
});
