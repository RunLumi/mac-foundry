// Compares src/data/releases.json with the public Mac App Store (US) lookup.
// Fails when a listed app's price, version, name or languages changed, when a listed app
// is gone, or when an app that the site marks "in development" is on sale.
// Run before every deploy:  npm run check:store
// Reads src/data/releases.json; every facts file must have a bundle ID there.
import { readdirSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const data = JSON.parse(readFileSync(join(root, 'src/data/releases.json'), 'utf8'));
const releaseBlocks = Object.entries(data.releases).map(([slug, release]) => ({ slug, ...release }));
const bundleIds = data.bundleIds;
const factSlugs = readdirSync(join(root, 'src/data/facts'))
  .filter((file) => file.endsWith('.json'))
  .map((file) => file.replace(/\.json$/, ''));
const unmapped = factSlugs.filter((slug) => !bundleIds[slug]);
if (unmapped.length > 0) {
  console.error(`No bundle ID in releases.json for: ${unmapped.join(', ')}. The store check would skip them.`);
  process.exit(1);
}

const lookup = async (query) => {
  const response = await fetch(`https://itunes.apple.com/lookup?${query}&country=us&entity=macSoftware`);
  if (!response.ok) throw new Error(`App Store lookup failed: HTTP ${response.status} for ${query}`);
  const data = await response.json();
  return data.results?.[0] ?? null;
};

const problems = [];

for (const release of releaseBlocks) {
  const live = await lookup(`id=${release.appStoreId}`);
  if (!live) {
    problems.push(`${release.slug}: listed as available, but App Store id ${release.appStoreId} is not on sale in the US.`);
    continue;
  }
  if (live.formattedPrice !== release.price) problems.push(`${release.slug}: price is ${live.formattedPrice} on the store, ${release.price} on the site.`);
  if (live.version !== release.version) problems.push(`${release.slug}: version is ${live.version} on the store, ${release.version} on the site.`);
  if (live.trackName !== release.storeName) problems.push(`${release.slug}: name is "${live.trackName}" on the store, "${release.storeName}" on the site.`);
  const storeLanguages = [...(live.languageCodesISO2A ?? [])].sort().join(' ');
  const siteLanguages = [...(release.languages ?? [])].sort().join(' ');
  if (storeLanguages !== siteLanguages) problems.push(`${release.slug}: languages are "${storeLanguages}" on the store, "${siteLanguages}" on the site.`);
}

const listed = new Set(releaseBlocks.map((release) => release.slug));
for (const [slug, bundleId] of Object.entries(bundleIds)) {
  if (listed.has(slug)) continue;
  const live = await lookup(`bundleId=${bundleId}`);
  if (live) problems.push(`${slug}: on sale as "${live.trackName}" (${live.formattedPrice}, id ${live.trackId}) but marked in development.`);
}

if (problems.length > 0) {
  console.error('The site and the Mac App Store disagree. Update src/data/releases.json:');
  for (const problem of problems) console.error(`- ${problem}`);
  process.exit(1);
}
console.log(`Store check passed: ${releaseBlocks.length} available, ${Object.keys(bundleIds).length - releaseBlocks.length} not on sale.`);
