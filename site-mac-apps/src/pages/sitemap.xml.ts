import type { APIRoute } from 'astro';
import { PAGE_PATH, SITE_ORIGIN } from '../data/apps';

export const prerender = true;

// Lists every indexable URL on this site. Crawlers only read robots.txt at the
// host root, so the root site's robots.txt must point at this file.
export const GET: APIRoute = () => {
  const urls = [new URL(PAGE_PATH, SITE_ORIGIN).toString()];
  const body = [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ...urls.map((url) => `  <url><loc>${url}</loc></url>`),
    '</urlset>',
    '',
  ].join('\n');

  return new Response(body, {
    headers: { 'Content-Type': 'application/xml; charset=utf-8' },
  });
};
