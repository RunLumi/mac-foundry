import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import vm from 'node:vm';

const source = readFileSync(resolve(import.meta.dirname, '../public/landing-analytics.js'), 'utf8');

function runAnalytics({
  href = 'https://runlumi.app/mac-apps/redline/?utm_source=test#secret',
  referrer = 'https://runlumi.app/mac-apps/?q=doc#section',
  navigator = {},
  windowDoNotTrack,
} = {}) {
  const url = new URL(href);
  const appended = [];
  const win = {
    ...(windowDoNotTrack !== undefined ? { doNotTrack: windowDoNotTrack } : {}),
  };
  const context = vm.createContext({
    URL,
    Date,
    location: {
      hostname: url.hostname,
      origin: url.origin,
      pathname: url.pathname,
      search: url.search,
      hash: url.hash,
    },
    document: {
      referrer,
      createElement: (tag) => ({ tag }),
      head: { appendChild: (node) => appended.push(node) },
    },
    navigator,
    window: win,
  });
  vm.runInContext(source, context);
  return { dataLayer: win.dataLayer, appended };
}

test('loads GA4 on runlumi.app with stripped URL/referrer and ad signals disabled', () => {
  const { dataLayer, appended } = runAnalytics();
  assert.equal(appended.length, 1);
  assert.equal(appended[0].tag, 'script');
  assert.equal(appended[0].async, true);
  assert.equal(appended[0].src, 'https://www.googletagmanager.com/gtag/js?id=G-V8Y0WNBFML');
  assert.equal(dataLayer.length, 2);
  assert.equal(dataLayer[1][0], 'config');
  assert.equal(dataLayer[1][1], 'G-V8Y0WNBFML');
  assert.deepEqual(
    { ...dataLayer[1][2] },
    {
      page_location: 'https://runlumi.app/mac-apps/redline/',
      page_referrer: 'https://runlumi.app/mac-apps/',
      allow_google_signals: false,
      allow_ad_personalization_signals: false,
    },
  );
});

test('reduces cross-origin referrer to origin and clears malformed referrer', () => {
  const cross = runAnalytics({ referrer: 'https://search.example/results?q=mac+pdf#top' });
  assert.equal(cross.dataLayer[1][2].page_referrer, 'https://search.example/');
  const bad = runAnalytics({ referrer: 'not a valid url' });
  assert.equal(bad.dataLayer[1][2].page_referrer, '');
});

test('allows documented RunLumi subdomains and skips local or spoofed hosts', () => {
  for (const host of ['www.runlumi.app', 'tiniapps.runlumi.app']) {
    const res = runAnalytics({ href: `https://${host}/mac-apps/` });
    assert.equal(res.appended.length, 1, host);
  }
  for (const href of [
    'http://localhost:4321/mac-apps/',
    'https://evilrunlumi.app/mac-apps/',
    'https://runlumi.app.evil.example/mac-apps/',
  ]) {
    const res = runAnalytics({ href });
    assert.equal(res.dataLayer, undefined, href);
    assert.equal(res.appended.length, 0, href);
  }
});

test('skips loading analytics when GPC or Do Not Track is set', () => {
  for (const opts of [
    { navigator: { globalPrivacyControl: true } },
    { navigator: { doNotTrack: '1' } },
    { windowDoNotTrack: '1' },
  ]) {
    const res = runAnalytics(opts);
    assert.equal(res.dataLayer, undefined);
    assert.equal(res.appended.length, 0);
  }
  const notSet = runAnalytics({ navigator: { globalPrivacyControl: false, doNotTrack: '0' } });
  assert.equal(notSet.appended.length, 1);
});
