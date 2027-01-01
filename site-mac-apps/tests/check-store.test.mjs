// Offline checks for scripts/check-store-lib.mjs.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { buildLookupUrl, compareRelease } from '../scripts/check-store-lib.mjs';

const RELEASE = {
  appStoreId: '6844360696',
  storeName: 'Form Merge: PDF Mail Merge',
  price: '$29.99',
  priceValue: '29.99',
  priceCurrency: 'USD',
  version: '1.0',
  minimumMacOS: '15.0',
  languages: ['EN'],
};

const LIVE = {
  bundleId: 'com.runlumi.formmerge',
  trackName: 'Form Merge: PDF Mail Merge',
  formattedPrice: '$29.99',
  price: 29.99,
  currency: 'USD',
  version: '1.0',
  minimumOsVersion: '15.0',
  languageCodesISO2A: ['EN'],
};

test('buildLookupUrl encodes values and rejects unknown parameters', () => {
  assert.equal(
    buildLookupUrl('id', '6844360696'),
    'https://itunes.apple.com/lookup?id=6844360696&country=us&entity=macSoftware',
  );
  assert.equal(
    buildLookupUrl('bundleId', 'com.runlumi.test&evil=1'),
    'https://itunes.apple.com/lookup?bundleId=com.runlumi.test%26evil%3D1&country=us&entity=macSoftware',
  );
  assert.throws(() => buildLookupUrl('country', 'vn'), /Unsupported App Store lookup parameter/);
});

test('compareRelease accepts matching store metadata and ignores language order', () => {
  assert.deepEqual(compareRelease('formmerge', RELEASE, LIVE, 'com.runlumi.formmerge'), []);
  assert.deepEqual(
    compareRelease(
      'redline',
      { ...RELEASE, languages: ['ZH', 'EN', 'DE'] },
      { ...LIVE, languageCodesISO2A: ['DE', 'ZH', 'EN'] },
      'com.runlumi.formmerge',
    ),
    [],
  );
});

test('compareRelease reports missing app and every drifted metadata field', () => {
  assert.match(compareRelease('formmerge', RELEASE, null, 'com.runlumi.formmerge')[0], /not on sale/);
  const problems = compareRelease(
    'formmerge',
    RELEASE,
    {
      bundleId: 'com.other.app',
      trackName: 'Different Name',
      formattedPrice: '$39.99',
      price: 39.99,
      currency: 'EUR',
      version: '1.1',
      minimumOsVersion: '15.2',
      languageCodesISO2A: ['EN', 'FR'],
    },
    'com.runlumi.formmerge',
  );
  assert.equal(problems.length, 8);
  assert.ok(problems.some((p) => p.includes('bundle ID')));
  assert.ok(problems.some((p) => p.includes('currency')));
  assert.ok(problems.some((p) => p.includes('priceValue')));
  assert.ok(problems.some((p) => p.includes('minimumOsVersion')));
  assert.ok(problems.some((p) => p.includes('languages')));
  assert.ok(
    compareRelease('formmerge', { ...RELEASE, priceValue: '29.99 ' }, LIVE, 'com.runlumi.formmerge').some(
      (p) => p.includes('priceValue'),
    ),
  );
});
