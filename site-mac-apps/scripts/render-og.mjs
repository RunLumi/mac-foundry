// Renders the 1200x630 share images in public/og/ from the facts files.
// Social networks do not render SVG og:images, so each page gets a PNG.
//
//   CHROME_BIN=/path/to/chrome node scripts/render-og.mjs
//
// CHROME_BIN may be any Chromium or Chrome binary that supports --headless and
// --screenshot (for example Playwright's chrome-headless-shell). Run it after
// changing a facts file, a release or an icon, then commit the PNGs.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync, mkdirSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const factsDir = join(root, 'src/data/facts');
const outDir = join(root, 'public/og');
const iconsDir = join(root, 'public/icons');
const chrome = process.env.CHROME_BIN;

if (!chrome) {
  console.error('Set CHROME_BIN to a Chromium or Chrome binary.');
  process.exit(1);
}

// Prices for live apps come from releases.json, the same data the site uses.
const { releases } = JSON.parse(readFileSync(join(root, 'src/data/releases.json'), 'utf8'));
const livePrice = (slug) => releases[slug]?.price ?? null;

const escapeHtml = (value) =>
  String(value).replace(/[&<>"']/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[ch]);

const page = ({ title, subtitle, status, live, icon }) => `<!doctype html>
<html><head><meta charset="utf-8"><style>
  html,body{margin:0;width:1200px;height:630px;background:#f3efe6;color:#1d1b17;overflow:hidden}
  body{font-family:-apple-system,'Helvetica Neue',Arial,sans-serif;position:relative}
  .bar{position:absolute;left:80px;top:80px;width:10px;height:470px;background:${live ? '#1f6b45' : '#a63f28'}}
  .wrap{position:absolute;left:130px;top:96px;right:90px}
  img{width:132px;height:132px;display:block;margin:0 0 28px -8px}
  h1{font-family:'Iowan Old Style',Palatino,Georgia,serif;font-size:76px;line-height:1.02;margin:0 0 18px}
  p{font-size:36px;line-height:1.25;margin:0;color:#57524a;max-width:900px}
  .status{position:absolute;left:130px;bottom:72px;font-size:28px;font-weight:600;color:${live ? '#1f6b45' : '#a63f28'}}
  .brand{position:absolute;right:90px;bottom:72px;font-family:'Iowan Old Style',Palatino,Georgia,serif;font-size:30px;font-weight:700}
</style></head><body>
  <div class="bar"></div>
  <div class="wrap">
    ${icon ? `<img src="${icon}" alt="">` : ''}
    <h1>${escapeHtml(title)}</h1>
    <p>${escapeHtml(subtitle)}</p>
  </div>
  <div class="status">${escapeHtml(status)}</div>
  <div class="brand">RunLumi · Mac apps</div>
</body></html>`;

const render = (name, html, workDir) => {
  const htmlPath = join(workDir, `${name}.html`);
  writeFileSync(htmlPath, html);
  execFileSync(
    chrome,
    [
      '--headless',
      '--hide-scrollbars',
      '--allow-file-access-from-files',
      `--user-data-dir=${join(workDir, 'profile')}`,
      `--screenshot=${join(outDir, `${name}.png`)}`,
      '--window-size=1200,630',
      pathToFileURL(htmlPath).href,
    ],
    { stdio: 'ignore', timeout: 60_000 },
  );
  const png = join(outDir, `${name}.png`);
  if (!existsSync(png) || statSync(png).size === 0) throw new Error(`Chrome did not write ${png}`);
  console.log(`og/${name}.png`);
};

mkdirSync(outDir, { recursive: true });
const workDir = mkdtempSync(join(tmpdir(), 'og-'));
try {
  const facts = readdirSync(factsDir)
    .filter((file) => file.endsWith('.json'))
    .map((file) => JSON.parse(readFileSync(join(factsDir, file), 'utf8')));

  for (const app of facts) {
    const price = livePrice(app.slug);
    render(
      app.slug,
      page({
        title: app.name,
        subtitle: app.tagline,
        status: price ? `On the Mac App Store · ${price}` : 'In development',
        live: Boolean(price),
        icon: pathToFileURL(join(iconsDir, `${app.slug}.png`)).href,
      }),
      workDir,
    );
  }

  const liveCount = facts.filter((app) => livePrice(app.slug)).length;
  render(
    'home',
    page({
      title: 'Mac apps that keep your files on your Mac',
      subtitle: 'Compare contracts, number exhibits, fill PDF forms and more. No account, no upload.',
      status: `${facts.length} apps · ${liveCount} on the Mac App Store`,
      live: liveCount > 0,
      icon: null,
    }),
    workDir,
  );
} finally {
  rmSync(workDir, { recursive: true, force: true });
}
