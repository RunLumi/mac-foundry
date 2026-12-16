import type { APIRoute } from 'astro';
import { APPS, PAGE_DESCRIPTION, SITE_ORIGIN } from '../data/apps';

export const prerender = true;

// llms.txt is a plain-text summary for language-model crawlers. It states the
// facts a model should not guess: nothing is released, and there is no price.
export const GET: APIRoute = () => {
  const lines = [
    '# RunLumi Mac apps',
    '',
    `> ${PAGE_DESCRIPTION}`,
    '',
    'Status: all apps are in development. None is available to download, and no release date or price has been announced.',
    '',
    `Main page: ${SITE_ORIGIN}/mac-apps/`,
    `Company site: ${SITE_ORIGIN}/`,
    '',
    '## Apps in development',
    '',
    ...APPS.map((app) => `- ${app.name}: ${app.job} (${SITE_ORIGIN}/mac-apps/#${app.slug})`),
    '',
  ];

  return new Response(lines.join('\n'), {
    headers: { 'Content-Type': 'text/plain; charset=utf-8' },
  });
};
