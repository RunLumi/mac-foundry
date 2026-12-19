// Pure helpers for scripts/indexnow.mjs, kept apart so tests can run them offline.

export const KEY_FILE = /^[0-9a-f]{32}\.txt$/;

// The one key file name in public/ becomes the key.
export function keyFromFiles(names) {
  const keyFiles = names.filter((name) => KEY_FILE.test(name));
  if (keyFiles.length !== 1) throw new Error(`Expected one IndexNow key file in public/, found ${keyFiles.length}`);
  return keyFiles[0].slice(0, -4);
}

// Sitemap <loc> values, all of which must sit under the key file's folder.
export function urlsFromSitemap(xml, prefix) {
  const urls = [...xml.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]);
  if (urls.length === 0) throw new Error('No URLs in dist/mac-apps/sitemap.xml: run npm run build first');
  const outside = urls.filter((url) => !url.startsWith(prefix));
  if (outside.length) throw new Error(`URLs outside the key location's folder: ${outside.join(', ')}`);
  return urls;
}

// Right after `wrangler deploy` the edge can still serve the old assets, so poll
// the key file a few times before giving up. Network errors count as "not yet".
export async function waitForKey(url, key, { fetchFn = fetch, tries = 6, delayMs = 5000, sleep } = {}) {
  const pause = sleep ?? ((ms) => new Promise((done) => setTimeout(done, ms)));
  for (let attempt = 1; attempt <= tries; attempt += 1) {
    const text = await fetchFn(url)
      .then((r) => (r.ok ? r.text() : ''))
      .catch(() => '');
    if (text.trim() === key) return attempt;
    if (attempt < tries) await pause(delayMs);
  }
  throw new Error(`${url} does not serve the key after ${tries} tries: deploy first`);
}
