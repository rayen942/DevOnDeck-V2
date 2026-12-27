import test from 'node:test';
import assert from 'node:assert/strict';

const { validateCity, validatePersonName, validateTitle } = await import(
  '../src/features/profile/utils/profileValidators.js'
);

test('validateTitle rejects empty or oversized values and accepts valid titles', () => {
  assert.ok(validateTitle('   '));
  assert.ok(validateTitle('a'.repeat(101)));
  assert.equal(validateTitle('Développeur Full Stack'), '');
});

test('validateCity allows empty value and rejects oversized values', () => {
  assert.equal(validateCity(''), '');
  assert.equal(validateCity('Tunis'), '');
  assert.ok(validateCity('a'.repeat(101)));
});

test('validatePersonName validates required names', () => {
  assert.ok(validatePersonName('', 'prénom'));
  assert.equal(validatePersonName('Ada', 'prénom'), '');
});
