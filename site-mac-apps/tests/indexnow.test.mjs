// Offline checks for the IndexNow helpers and the deploy script that runs them.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { keyFromFiles, urlsFromSitemap, waitForKey } from '../scripts/indexnow-lib.mjs';

const KEY = 'e19078226f062fec6c7022143ccff8c4';
const PREFIX = 'https://runlumi.app/mac-apps/';
const reply = (ok, text) => Promise.resolve({ ok, text: () => Promise.resolve(text) });
const noSleep = () => Promise.resolve();

test('keyFromFiles takes the single 32-hex .txt name', () => {
  assert.equal(keyFromFiles(['robots.txt', `${KEY}.txt`, 'og']), KEY);
  assert.throws(() => keyFromFiles(['robots.txt']), /found 0/);
  assert.throws(() => keyFromFiles([`${KEY}.txt`, `${'a'.repeat(32)}.txt`]), /found 2/);
});

test('urlsFromSitemap returns every loc and rejects empty or foreign URLs', () => {
  const xml = `<urlset><url><loc>${PREFIX}</loc></url><url><loc>${PREFIX}draw/</loc></url></urlset>`;
  assert.deepEqual(urlsFromSitemap(xml, PREFIX), [PREFIX, `${PREFIX}draw/`]);
  assert.throws(() => urlsFromSitemap('<urlset></urlset>', PREFIX), /No URLs/);
  assert.throws(() => urlsFromSitemap('<loc>https://runlumi.app/</loc>', PREFIX), /outside/);
});

test('waitForKey returns on the first try when the key is live', async () => {
  const attempt = await waitForKey('u', KEY, { fetchFn: () => reply(true, `${KEY}\n`), sleep: noSleep });
  assert.equal(attempt, 1);
});

test('waitForKey retries through 404s and network errors until the key appears', async () => {
  const answers = [() => reply(false, ''), () => Promise.reject(new Error('ENOTFOUND')), () => reply(true, KEY)];
  const sleeps = [];
  const attempt = await waitForKey('u', KEY, {
    fetchFn: () => answers.shift()(),
    delayMs: 7,
    sleep: (ms) => (sleeps.push(ms), Promise.resolve()),
  });
  assert.equal(attempt, 3);
  assert.deepEqual(sleeps, [7, 7]);
});

test('waitForKey gives up after the last try without sleeping again', async () => {
  let calls = 0;
  let sleeps = 0;
  await assert.rejects(
    waitForKey('https://x/k.txt', KEY, {
      fetchFn: () => (calls++, reply(true, 'stale')),
      tries: 3,
      sleep: () => (sleeps++, Promise.resolve()),
    }),
    /after 3 tries/,
  );
  assert.equal(calls, 3);
  assert.equal(sleeps, 2);
});

test('npm run deploy checks the build and store, deploys, then submits to IndexNow', () => {
  const pkg = JSON.parse(readFileSync(join(resolve(import.meta.dirname, '..'), 'package.json'), 'utf8'));
  const steps = pkg.scripts.deploy.split('&&').map((step) => step.trim());
  assert.deepEqual(steps, [
    'npm run build',
    'npm test',
    'npm run check:store',
    'npx --no-install wrangler deploy',
    'npm run indexnow',
  ]);
});
