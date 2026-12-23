import { CATALOG } from '../data/catalog';
import { GUIDES } from '../data/guides';
import type { CatalogApp } from '../data/types';
import { CONTENT_UPDATED, HOME_DESCRIPTION, HOME_URL, PUBLISHER, SITE_ORIGIN } from '../data/site';
import { SECTIONS } from '../data/sections';
import { statusLabel } from './format';

// Plain-text summaries for language-model crawlers (llms.txt convention). They
// state the facts a model should not guess: which app is on sale and at what
// price, which are not, and what each app does not do.

const statusLine = (app: CatalogApp): string =>
  app.release
    ? `On the Mac App Store, ${app.release.price} one-time, version ${app.release.version} (${app.release.appStoreUrl})`
    : 'In development. Not available to buy or download; no price or release date announced.';

const header = (): string[] => [
  '# RunLumi Mac apps',
  '',
  `> ${HOME_DESCRIPTION}`,
  '',
  `Maker: RunLumi (${SITE_ORIGIN}/). Publisher and seller: ${PUBLISHER.name}. Support: ${PUBLISHER.supportUrl}. Privacy: ${PUBLISHER.privacyUrl}.`,
  `Facts checked against the builds on ${CONTENT_UPDATED}. Prices and availability come only from the public Mac App Store listing.`,
  '',
];

export const llmsSummary = (): string =>
  [
    ...header(),
    '## Apps',
    '',
    ...CATALOG.map((app) => `- [${app.name}](${app.url}): ${app.tagline}. ${statusLabel(app)}.`),
    '',
    '## Guides',
    '',
    ...GUIDES.map((guide) => `- [${guide.title}](${guide.url}): ${guide.description}`),
    '',
    '## More',
    '',
    `- [How we build and test the apps](${HOME_URL}about/)`,
    `- [Full facts for every app](${HOME_URL}llms-full.txt)`,
    '',
    '## Other RunLumi sections',
    '',
    ...SECTIONS.map((section) => `- [${section.name}](${section.url})`),
    '',
  ].join('\n');

const bullets = (items: readonly string[]): string[] => items.map((item) => `- ${item}`);

const appBlock = (app: CatalogApp): string[] => [
  `## ${app.name}`,
  '',
  `URL: ${app.url}`,
  `Status: ${statusLine(app)}`,
  `Requires: macOS ${app.requirements.macOS ?? '(not recorded)'} or later`,
  `Interface languages: ${app.requirements.languages.join(', ')}`,
  '',
  app.summary,
  '',
  '### Features',
  ...bullets(app.features),
  '',
  '### Privacy',
  `- Processing: ${app.privacy.processing}`,
  `- Network: ${app.privacy.network}`,
  `- Account: ${app.privacy.account}`,
  '',
  '### Limits',
  ...bullets(app.limits),
  '',
  '### Questions',
  ...app.faqs.flatMap((faq) => [`Q: ${faq.q}`, `A: ${faq.a}`, '']),
];

export const llmsFull = (): string => [...header(), ...CATALOG.flatMap(appBlock)].join('\n');
