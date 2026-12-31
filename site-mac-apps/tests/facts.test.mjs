// Content rules for the facts files that feed every public page.
// Run: npm test   (node --test, no dependencies)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const factsDir = join(root, 'src/data/facts');
const files = readdirSync(factsDir).filter((file) => file.endsWith('.json'));
const facts = files.map((file) => ({ file, data: JSON.parse(readFileSync(join(factsDir, file), 'utf8')) }));
const releases = JSON.parse(readFileSync(join(root, 'src/data/releases.json'), 'utf8'));

const REQUIRED_TEXT = ['slug', 'name', 'track', 'tagline', 'job', 'summary'];
const REQUIRED_LISTS = { audience: 1, inputs: 1, outputs: 1, steps: 3, features: 4, limits: 2, faqs: 3 };
// Filler and hype the copy rules ban, plus words that imply proof we lack.
const BANNED = /\b(powerful|seamless(ly)?|effortless(ly)?|robust|revolutionary|cutting-edge|game-changing|supercharge|unlock|elevate|blazing|world-class|best-in-class|#1|number one|guaranteed?|HIPAA[- ]compliant|court[- ]compliant)\b/i;
const PRICE = /[$€£]\s?\d/;

const allText = (value) =>
  typeof value === 'string' ? [value] : Array.isArray(value) ? value.flatMap(allText) : value && typeof value === 'object' ? Object.values(value).flatMap(allText) : [];

test('there is one facts file per app, named after its slug', () => {
  assert.ok(facts.length >= 1);
  for (const { file, data } of facts) assert.equal(file, `${data.slug}.json`);
  const slugs = facts.map(({ data }) => data.slug);
  assert.equal(new Set(slugs).size, slugs.length, 'duplicate slug');
});

test('every facts file has the fields its page renders', () => {
  for (const { file, data } of facts) {
    for (const key of REQUIRED_TEXT) assert.ok(typeof data[key] === 'string' && data[key].trim(), `${file}: ${key} missing`);
    for (const [key, min] of Object.entries(REQUIRED_LISTS)) {
      assert.ok(Array.isArray(data[key]) && data[key].length >= min, `${file}: ${key} needs at least ${min}`);
    }
    for (const key of ['processing', 'network', 'account']) assert.ok(data.privacy?.[key], `${file}: privacy.${key} missing`);
    assert.equal(typeof data.privacy.makesNetworkConnections, 'boolean', `${file}: privacy.makesNetworkConnections must be true or false`);
    if (data.privacy.makesNetworkConnections) assert.ok(data.privacy.offlineSummary, `${file}: an app that connects needs privacy.offlineSummary`);
    assert.ok(Array.isArray(data.requirements?.languages) && data.requirements.languages.length > 0, `${file}: languages missing`);
    for (const faq of data.faqs) assert.ok(faq.q?.endsWith('?') && faq.a, `${file}: malformed FAQ "${faq.q}"`);
    for (const alt of data.alternatives) assert.ok(alt.name && alt.what && alt.source, `${file}: alternative needs name, what and source`);
  }
});

test('taglines fit a search result and a share card', () => {
  for (const { file, data } of facts) assert.ok(data.tagline.length <= 70, `${file}: tagline is ${data.tagline.length} characters`);
});

test('no facts file states a price; prices live only in releases.json', () => {
  for (const { file, data } of facts) {
    const hit = allText(data).find((text) => PRICE.test(text));
    assert.equal(hit, undefined, `${file}: price-like text "${hit}"`);
  }
});

test('copy avoids banned hype and unsupported claims', () => {
  for (const { file, data } of facts) {
    // A banned word is allowed only inside a denial ("not a guarantee", "does not establish HIPAA compliance").
    const denied = (text) => new RegExp(`\\b(not|no|never|without)\\b[^.]*${BANNED.source}`, 'i').test(text);
    const hit = allText(data).find((text) => BANNED.test(text) && !denied(text) && !text.trim().endsWith('?'));
    assert.equal(hit, undefined, `${file}: banned wording in "${hit}"`);
  }
});

test('every app has an icon, and every release names an app with facts', () => {
  for (const { data } of facts) assert.ok(existsSync(join(root, 'public/icons', `${data.slug}.png`)), `${data.slug}: icon missing`);
  for (const slug of Object.keys(releases.releases)) assert.ok(files.includes(`${slug}.json`), `releases.json: ${slug} has no facts file`);
  for (const { data } of facts) assert.ok(releases.bundleIds[data.slug], `${data.slug}: no bundle ID for the store check`);
});

test('a released app lists the languages of the version on sale', () => {
  for (const [slug, release] of Object.entries(releases.releases)) {
    const { data } = facts.find(({ file }) => file === `${slug}.json`);
    assert.ok(Array.isArray(release.languages) && release.languages.length > 0, `releases.json: ${slug} needs the store's language codes`);
    assert.equal(data.requirements.languages.length, release.languages.length, `${slug}: page lists ${data.requirements.languages.length} languages, the store version has ${release.languages.length}`);
  }
});

test('a released app does not promise work that is newer than the version on sale', () => {
  for (const [slug, release] of Object.entries(releases.releases)) {
    const { data } = facts.find(({ file }) => file === `${slug}.json`);
    const text = allText(data).join('\n').toLowerCase();
    assert.ok(Array.isArray(release.notInThisVersion), `releases.json: ${slug} needs notInThisVersion (may be empty)`);
    for (const phrase of release.notInThisVersion) assert.ok(!text.includes(phrase.toLowerCase()), `${slug}: "${phrase}" is not in ${release.version}`);
  }
});
