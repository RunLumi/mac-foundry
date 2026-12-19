// Tells IndexNow engines (Bing, Yandex, Seznam, Naver; not Google) which pages
// changed, after a deploy. Reads the URLs from the built sitemap and the key from
// the one public/<32 hex>.txt file, which the site serves at /mac-apps/<key>.txt.
//
//   npm run deploy                                   # build, test, deploy, then this
//   npm run build && npm run indexnow -- --dry-run   # print what would be sent
//   npm run indexnow                                 # resubmit after a deploy is live
//
// The key is public by design: it only proves the submitter controls the site.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { keyFromFiles, urlsFromSitemap, waitForKey } from './indexnow-lib.mjs';

const ENDPOINT = 'https://api.indexnow.org/indexnow';
const HOST = 'runlumi.app';
const root = new URL('..', import.meta.url).pathname;
const dryRun = process.argv.includes('--dry-run');

const key = keyFromFiles(readdirSync(join(root, 'public')));
const keyLocation = `https://${HOST}/mac-apps/${key}.txt`;
const sitemap = readFileSync(join(root, 'dist/mac-apps/sitemap.xml'), 'utf8');
const urlList = urlsFromSitemap(sitemap, `https://${HOST}/mac-apps/`);

const body = { host: HOST, key, keyLocation, urlList };
if (dryRun) {
  console.log(JSON.stringify(body, null, 2));
  process.exit(0);
}

await waitForKey(keyLocation, key);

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
