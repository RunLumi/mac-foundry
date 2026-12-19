import type { APIRoute } from 'astro';
import { CATALOG } from '../data/catalog';
import { GUIDES } from '../data/guides';
import { BASE_PATH, CONTENT_UPDATED, SITE_ORIGIN } from '../data/site';

export const prerender = true;

// Lists every indexable URL on this site. Crawlers read robots.txt only at the
// host root; the root site's robots.txt already points here.
const escapeXml = (value: string): string =>
  value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

export const GET: APIRoute = () => {
  const entries: { loc: string; lastmod: string; image?: string }[] = [
    { loc: new URL(BASE_PATH, SITE_ORIGIN).toString(), lastmod: CONTENT_UPDATED },
    { loc: new URL(`${BASE_PATH}about/`, SITE_ORIGIN).toString(), lastmod: CONTENT_UPDATED },
    ...CATALOG.map((app) => ({
      loc: app.url,
      lastmod: app.release?.checked ?? CONTENT_UPDATED,
      image: app.screenshot ? new URL(app.screenshot.src, SITE_ORIGIN).toString() : undefined,
    })),
    ...GUIDES.map((guide) => ({ loc: guide.url, lastmod: guide.updated })),
  ];

  const body = [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">',
    ...entries.map((entry) =>
      [
        '  <url>',
        `    <loc>${escapeXml(entry.loc)}</loc>`,
        `    <lastmod>${entry.lastmod}</lastmod>`,
        ...(entry.image ? [`    <image:image><image:loc>${escapeXml(entry.image)}</image:loc></image:image>`] : []),
        '  </url>',
      ].join('\n'),
    ),
    '</urlset>',
    '',
  ].join('\n');

  return new Response(body, { headers: { 'Content-Type': 'application/xml; charset=utf-8' } });
};
