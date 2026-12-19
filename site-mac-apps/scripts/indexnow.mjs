// Tells IndexNow engines (Bing, Yandex, Seznam, Naver; not Google) which pages
// changed, after a deploy. Reads the URLs from the built sitemap and the key from
// the one public/<32 hex>.txt file, which the site serves at /mac-apps/<key>.txt.
//
//   npm run build && npm run indexnow -- --dry-run   # print what would be sent
//   npm run indexnow                                 # after the deploy is live
//
// The key is public by design: it only proves the submitter controls the site.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const ENDPOINT = 'https://api.indexnow.org/indexnow';
const HOST = 'runlumi.app';
const root = new URL('..', import.meta.url).pathname;
const dryRun = process.argv.includes('--dry-run');

const keyFiles = readdirSync(join(root, 'public')).filter((name) => /^[0-9a-f]{32}\.txt$/.test(name));
if (keyFiles.length !== 1) throw new Error(`Expected one IndexNow key file in public/, found ${keyFiles.length}`);
const key = keyFiles[0].slice(0, -4);
const keyLocation = `https://${HOST}/mac-apps/${key}.txt`;

const sitemap = readFileSync(join(root, 'dist/mac-apps/sitemap.xml'), 'utf8');
const urlList = [...sitemap.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]);
if (urlList.length === 0) throw new Error('No URLs in dist/mac-apps/sitemap.xml: run npm run build first');
const outside = urlList.filter((url) => !url.startsWith(`https://${HOST}/mac-apps/`));
if (outside.length) throw new Error(`URLs outside the key location's folder: ${outside.join(', ')}`);

const body = { host: HOST, key, keyLocation, urlList };
if (dryRun) {
  console.log(JSON.stringify(body, null, 2));
  process.exit(0);
}

const live = await fetch(keyLocation).then((r) => (r.ok ? r.text() : ''));
if (live.trim() !== key) throw new Error(`${keyLocation} does not serve the key yet: deploy first`);

const response = await fetch(ENDPOINT, {
  method: 'POST',
  headers: { 'content-type': 'application/json; charset=utf-8' },
  body: JSON.stringify(body),
});
// 200 and 202 both mean accepted; anything else is a failure worth seeing.
if (response.status !== 200 && response.status !== 202) {
  throw new Error(`IndexNow answered ${response.status}: ${await response.text()}`);
}
console.log(`IndexNow accepted ${urlList.length} URLs (HTTP ${response.status}).`);
