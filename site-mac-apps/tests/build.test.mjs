// Checks the built site in dist/ for the SEO and GEO basics on every page.
// Run after `npm run build`:  npm test
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const dist = join(root, 'dist');
const site = join(dist, 'mac-apps');
const ORIGIN = 'https://runlumi.app';

const walk = (dir) =>
  readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });

assert.ok(existsSync(site), 'Run `npm run build` before the tests.');
const htmlFiles = walk(site).filter((file) => file.endsWith('.html'));
const pages = htmlFiles
  .filter((file) => !file.endsWith('404.html'))
  .map((file) => ({ file: relative(site, file), html: readFileSync(file, 'utf8') }));
const notFound = readFileSync(join(site, '404.html'), 'utf8');

const all = (html, pattern) => [...html.matchAll(pattern)].map((match) => match[1]);
const one = (html, pattern) => pattern.exec(html)?.[1];
const jsonLd = (html) => all(html, /<script type="application\/ld\+json">([\s\S]*?)<\/script>/g).map((text) => JSON.parse(text));
const nodes = (html) => jsonLd(html).flatMap((doc) => doc['@graph'] ?? [doc]);
const urlFor = (file) => `${ORIGIN}/mac-apps/${file.replace(/index\.html$/, '')}`;

test('every page loads Google Analytics and shows its disclosure inside main', () => {
  const analytics = readFileSync(join(site, 'landing-analytics.js'), 'utf8');
  assert.match(analytics, /G-V8Y0WNBFML/);
  assert.match(analytics, /location\.pathname/);
  assert.doesNotMatch(analytics, /location\.search/);
  assert.doesNotMatch(analytics, /location\.hash/);
  assert.match(analytics, /globalPrivacyControl/);
  assert.match(analytics, /doNotTrack/);
  assert.match(analytics, /allow_google_signals:\s*false/);
  assert.match(analytics, /allow_ad_personalization_signals:\s*false/);
  for (const { file, html } of [...pages, { file: '404.html', html: notFound }]) {
    assert.match(html, /<script[^>]+src="\/mac-apps\/landing-analytics\.js"><\/script>/, `${file}: analytics script`);
    assert.match(
      html,
      /<main[\s\S]*class="analytics-disclosure"[\s\S]*Global Privacy Control\s+or Do Not Track[\s\S]*<\/main>/,
      `${file}: disclosure inside main`,
    );
  }
});

test('every page has one h1, a unique title and description, and a self canonical', () => {
  const titles = new Set();
  const descriptions = new Set();
  for (const { file, html } of pages) {
    assert.equal(all(html, /<h1[\s>]()/g).length, 1, `${file}: needs exactly one h1`);
    const title = one(html, /<title>([^<]+)<\/title>/);
    const description = one(html, /<meta name="description" content="([^"]+)"/);
    assert.ok(title && !titles.has(title), `${file}: missing or duplicate title`);
    assert.ok(description && !descriptions.has(description), `${file}: missing or duplicate description`);
    assert.ok(description.length <= 160, `${file}: description is ${description.length} characters`);
    titles.add(title);
    descriptions.add(description);
    assert.equal(one(html, /<link rel="canonical" href="([^"]+)"/), urlFor(file), `${file}: canonical`);
    assert.match(html, /<html lang="en">/, `${file}: lang`);
  }
});

test('every page has share tags pointing at a PNG that exists', () => {
  for (const { file, html } of pages) {
    const image = one(html, /<meta property="og:image" content="([^"]+)"/);
    assert.ok(image?.endsWith('.png'), `${file}: og:image should be a PNG`);
    assert.ok(existsSync(join(dist, new URL(image).pathname)), `${file}: ${image} not built`);
  }
});

test('structured data parses and states only visible facts', () => {
  for (const { file, html } of pages) {
    const graph = nodes(html);
    assert.ok(graph.some((node) => node['@type'] === 'Organization'), `${file}: Organization`);
    const crumbs = graph.find((node) => node['@type'] === 'BreadcrumbList');
    const visibleCrumbs = one(html, /<nav class="crumbs"[^>]*>([\s\S]*?)<\/nav>/);
    assert.equal(Boolean(crumbs), Boolean(visibleCrumbs), `${file}: BreadcrumbList and visible breadcrumb must go together`);
    for (const item of crumbs?.itemListElement ?? []) assert.ok(visibleCrumbs.includes(item.name), `${file}: crumb "${item.name}" not visible`);
    for (const node of graph) {
      assert.equal(node.aggregateRating, undefined, `${file}: no ratings until real ones exist`);
      assert.equal(node.review, undefined, `${file}: no reviews`);
      if (node['@type'] === 'SoftwareApplication' && node.offers) {
        assert.ok(html.includes(`$${node.offers.price}`), `${file}: offer price must be visible on the page`);
      }
    }
  }
});

const releaseData = JSON.parse(readFileSync(join(root, 'src/data/releases.json'), 'utf8'));
const factSlugs = readdirSync(join(root, 'src/data/facts')).filter((f) => f.endsWith('.json')).map((f) => f.replace(/\.json$/, ''));
const onSale = new Set(Object.keys(releaseData.releases));
const appPage = (slug) => pages.find(({ file }) => file === `${slug}/index.html`);
// Visible text of the app's own content: drop the related-apps list (it may show
// another app's price) and image tags (screenshot alt text may quote synthetic amounts).
const ownContent = (html) =>
  one(html, /<main[\s\S]*?>([\s\S]*?)<\/main>/).split('id="related-title"')[0].replace(/<img\b[^>]*>/g, '');

test('every facts file has a built page', () => {
  assert.ok(factSlugs.length > 0);
  for (const slug of factSlugs) assert.ok(appPage(slug), `${slug}: page not built`);
});

test('apps not in releases.json show no price, offer or store link anywhere on their page', () => {
  const unreleased = factSlugs.filter((slug) => !onSale.has(slug));
  assert.ok(unreleased.length > 0, 'expected at least one app in development');
  for (const slug of unreleased) {
    const { html } = appPage(slug);
    const app = nodes(html).find((node) => node['@type'] === 'SoftwareApplication' && node.url === urlFor(`${slug}/index.html`));
    assert.ok(app, `${slug}: SoftwareApplication for the page's own app`);
    assert.equal(app.offers, undefined, `${slug}: offer in JSON-LD`);
    assert.equal(app.installUrl, undefined, `${slug}: installUrl in JSON-LD`);
    assert.equal(app.creativeWorkStatus, 'In development', `${slug}: status`);
    const content = ownContent(html);
    assert.doesNotMatch(content, /apps\.apple\.com/, `${slug}: store link`);
    assert.doesNotMatch(content, /[$€£]\s?\d/, `${slug}: price`);
    assert.match(content, /is in development/, `${slug}: in-development notice`);
  }
});

test('apps in releases.json show their exact price, store link and offer', () => {
  for (const slug of onSale) {
    const release = releaseData.releases[slug];
    const { html } = appPage(slug);
    const app = nodes(html).find((node) => node['@type'] === 'SoftwareApplication' && node.url === urlFor(`${slug}/index.html`));
    assert.equal(app.offers.price, release.priceValue, `${slug}: offer price`);
    assert.equal(app.offers.priceCurrency, release.priceCurrency, `${slug}: currency`);
    assert.equal(app.name, release.storeName, `${slug}: store name`);
    const content = ownContent(html);
    assert.ok(content.includes(release.price), `${slug}: visible price`);
    assert.ok(content.includes(release.storeName.replace(/&/g, '&amp;')), `${slug}: visible store name`);
    assert.ok(content.includes(release.appStoreUrl.replace(/&/g, '&amp;')), `${slug}: store link`);
  }
});

test('the home page lists every app on sale, with its price, before the apps in development', () => {
  const { html } = pages.find(({ file }) => file === 'index.html');
  const live = one(html, /<ul class="ledger" aria-labelledby="on-sale"[^>]*>([\s\S]*?)<\/ul>/);
  assert.ok(live, 'home: no list of apps on sale');
  for (const slug of onSale) {
    const row = one(live, new RegExp(`<li class="app-row" id="${slug}"[^>]*>([\\s\\S]*?)</li>`));
    assert.ok(row, `home: ${slug} is not in the list of apps on sale`);
    assert.ok(row.includes(releaseData.releases[slug].price), `home: ${slug} price`);
  }
  assert.equal(all(live, /<li class="app-row"()/g).length, onSale.size, 'home: only apps on sale in that list');
  assert.ok(html.indexOf('id="on-sale"') < html.indexOf('in development</h3>'), 'home: apps on sale come first');
});

test('llms-full.txt gives a price only to apps on sale', () => {
  const full = readFileSync(join(site, 'llms-full.txt'), 'utf8');
  const blocks = full.split(/^## /m).slice(1);
  assert.equal(blocks.length, factSlugs.length, 'one block per app');
  for (const block of blocks) {
    const url = one(block, /^URL: (\S+)$/m);
    const slug = new URL(url).pathname.split('/').filter(Boolean).at(-1);
    if (onSale.has(slug)) {
      assert.ok(block.includes(releaseData.releases[slug].price), `${slug}: price missing`);
    } else {
      assert.doesNotMatch(block, /apps\.apple\.com|[$€£]\s?\d/, `${slug}: price or store link in llms-full.txt`);
    }
  }
});

test('internal links resolve to built pages', () => {
  const missing = [];
  for (const { file, html } of [...pages, { file: '404.html', html: readFileSync(join(site, '404.html'), 'utf8') }]) {
    for (const href of all(html, /href="(\/mac-apps\/[^"#]*)/g)) {
      const target = join(dist, href.endsWith('/') ? `${href}index.html` : href);
      if (!existsSync(target)) missing.push(`${file} -> ${href}`);
    }
  }
  assert.deepEqual(missing, []);
});

test('images carry dimensions and alt text', () => {
  for (const { file, html } of pages) {
    for (const tag of all(html, /(<img\b[^>]*>)/g)) {
      assert.match(tag, /\bwidth="\d+"/, `${file}: ${tag} needs width`);
      assert.match(tag, /\bheight="\d+"/, `${file}: ${tag} needs height`);
      assert.match(tag, /\balt="/, `${file}: ${tag} needs alt`);
    }
  }
});

test('images are served near their display size', () => {
  const missing = [];
  let srcsets = 0;
  for (const { file, html } of pages) {
    for (const tag of all(html, /(<img\b[^>]*>)/g)) {
      if (/class="app-icon"/.test(tag)) {
        assert.match(tag, /src="\/mac-apps\/icons\/[a-z]+-112\.png"/, `${file}: list icon should use the 112 px file: ${tag}`);
      }
      if (/src="\/mac-apps\/shots\//.test(tag)) {
        assert.match(tag, /\bsrcset="/, `${file}: screenshot needs srcset: ${tag}`);
        assert.match(tag, /\bsizes="/, `${file}: screenshot needs sizes: ${tag}`);
        assert.doesNotMatch(tag, /fetchpriority="high"/, `${file}: screenshots are not the LCP element`);
      }
      const srcset = one(tag, /\bsrcset="([^"]+)"/);
      if (!srcset) continue;
      srcsets += 1;
      for (const candidate of srcset.split(',')) {
        const url = candidate.trim().split(/\s+/)[0];
        if (!existsSync(join(site, url.replace(/^\/mac-apps\//, '')))) missing.push(`${file} -> ${url}`);
      }
    }
  }
  assert.ok(srcsets > 0, 'expected screenshots with srcset');
  assert.deepEqual(missing, []);
});

test('the IndexNow key file is published and matches its name', () => {
  const keys = readdirSync(site).filter((name) => /^[0-9a-f]{32}\.txt$/.test(name));
  assert.equal(keys.length, 1, 'expected exactly one IndexNow key file');
  assert.equal(readFileSync(join(site, keys[0]), 'utf8').trim(), keys[0].slice(0, -4));
});

test('sitemap lists every indexable page and nothing else', () => {
  const sitemap = readFileSync(join(site, 'sitemap.xml'), 'utf8');
  const locs = new Set(all(sitemap, /<loc>([^<]+)<\/loc>/g));
  const expected = new Set(pages.map(({ file }) => urlFor(file)));
  assert.deepEqual([...locs].sort(), [...expected].sort());
});

test('llms.txt links every app page', () => {
  const llms = readFileSync(join(site, 'llms.txt'), 'utf8');
  for (const slug of factSlugs) assert.ok(llms.includes(urlFor(`${slug}/index.html`)), `llms.txt misses ${slug}`);
});

test('every page and llms.txt link the other RunLumi sections', () => {
  const sections = [
    ['Browser games', 'https://runlumi.app/webgames'],
    ['Mobile games', 'https://runlumi.app/games/'],
    ['iPhone and Android apps', 'https://runlumi.app/apps/'],
    ['Windows apps', 'https://runlumi.app/windows/'],
    ['Developer tools', 'https://runlumi.app/dev-tools/'],
    ['Agent skills', 'https://runlumi.app/skills/'],
  ];
  for (const { file, html } of [...pages, { file: '404.html', html: notFound }]) {
    const nav = one(html, /<nav class="foot-sections"[^>]*>([\s\S]*?)<\/nav>/);
    assert.ok(nav, `${file}: section links missing from the footer`);
    const links = [...nav.matchAll(/<a href="([^"]+)"[^>]*>([^<]+)<\/a>/g)].map((match) => [match[2], match[1]]);
    assert.deepEqual(links, sections, `${file}: section links`);
  }
  const llms = readFileSync(join(site, 'llms.txt'), 'utf8');
  for (const [name, url] of sections) assert.ok(llms.includes(`- [${name}](${url})`), `llms.txt misses ${url}`);
});
