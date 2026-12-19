import type { CatalogApp, Faq } from '../data/types';
import { BRAND, CONTENT_UPDATED, HOME_URL, PUBLISHER, SAME_AS, SITE_NAME, SITE_ORIGIN } from '../data/site';

// JSON-LD builders. Every property states a fact that is also visible on the
// page. No ratings, reviews or offers are emitted for an app that is not on
// sale, and no aggregateRating is emitted at all until real ratings exist.

type Json = Record<string, unknown>;

export const ORG_ID = `${SITE_ORIGIN}/#organization`;
export const PUBLISHER_ID = `${PUBLISHER.url}#organization`;
export const WEBSITE_ID = `${HOME_URL}#website`;

export const organizationNodes = (): Json[] => [
  {
    '@type': 'Organization',
    '@id': ORG_ID,
    name: BRAND,
    url: `${SITE_ORIGIN}/`,
    sameAs: SAME_AS,
  },
  {
    '@type': 'Organization',
    '@id': PUBLISHER_ID,
    name: PUBLISHER.name,
    url: PUBLISHER.url,
    brand: { '@id': ORG_ID },
  },
  {
    '@type': 'WebSite',
    '@id': WEBSITE_ID,
    url: HOME_URL,
    name: SITE_NAME,
    inLanguage: 'en',
    publisher: { '@id': ORG_ID },
  },
];

export interface Crumb {
  readonly name: string;
  readonly url: string;
}

export const breadcrumbNode = (crumbs: readonly Crumb[]): Json => ({
  '@type': 'BreadcrumbList',
  itemListElement: crumbs.map((crumb, index) => ({
    '@type': 'ListItem',
    position: index + 1,
    name: crumb.name,
    item: crumb.url,
  })),
});

export const webPageNode = (url: string, name: string, description: string, aboutId?: string): Json => ({
  '@type': 'WebPage',
  '@id': `${url}#webpage`,
  url,
  name,
  description,
  inLanguage: 'en',
  isPartOf: { '@id': WEBSITE_ID },
  dateModified: CONTENT_UPDATED,
  ...(aboutId ? { about: { '@id': aboutId }, mainEntity: { '@id': aboutId } } : {}),
});

export const faqNode = (url: string, faqs: readonly Faq[]): Json => ({
  '@type': 'FAQPage',
  '@id': `${url}#faq`,
  mainEntity: faqs.map((faq) => ({
    '@type': 'Question',
    name: faq.q,
    acceptedAnswer: { '@type': 'Answer', text: faq.a },
  })),
});

export const appId = (app: CatalogApp): string => `${app.url}#app`;

export const softwareNode = (app: CatalogApp): Json => {
  const base: Json = {
    '@type': 'SoftwareApplication',
    '@id': appId(app),
    name: app.release?.storeName ?? app.storeName ?? app.name,
    alternateName: app.name,
    description: app.job,
    url: app.url,
    applicationCategory: app.group === 'professional' ? 'BusinessApplication' : 'UtilitiesApplication',
    operatingSystem: app.requirements.macOS ? `macOS ${app.requirements.macOS} or later` : 'macOS',
    image: new URL(app.icon, SITE_ORIGIN).toString(),
    brand: { '@id': ORG_ID },
    publisher: { '@id': PUBLISHER_ID },
    inLanguage: app.requirements.languages.length > 0 ? app.requirements.languages : undefined,
    featureList: app.features,
    ...(app.screenshot ? { screenshot: new URL(app.screenshot.src, SITE_ORIGIN).toString() } : {}),
  };

  if (!app.release) {
    return { ...base, creativeWorkStatus: 'In development' };
  }

  return {
    ...base,
    softwareVersion: app.release.version,
    datePublished: app.release.firstReleased,
    installUrl: app.release.appStoreUrl,
    downloadUrl: app.release.appStoreUrl,
    sameAs: [app.release.appStoreUrl],
    offers: {
      '@type': 'Offer',
      price: app.release.priceValue,
      priceCurrency: app.release.priceCurrency,
      availability: 'https://schema.org/InStock',
      url: app.release.appStoreUrl,
      seller: { '@id': PUBLISHER_ID },
    },
  };
};

export const itemListNode = (id: string, name: string, apps: readonly CatalogApp[]): Json => ({
  '@type': 'ItemList',
  '@id': id,
  name,
  numberOfItems: apps.length,
  itemListElement: apps.map((app, index) => ({
    '@type': 'ListItem',
    position: index + 1,
    url: app.url,
    name: app.name,
  })),
});

export const graph = (nodes: readonly Json[]): string =>
  JSON.stringify({ '@context': 'https://schema.org', '@graph': [...organizationNodes(), ...nodes] }).replace(
    /</g,
    '\\u003c',
  );
