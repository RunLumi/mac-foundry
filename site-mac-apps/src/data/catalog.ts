import type { AppFacts, CatalogApp, Group, Screenshot } from './types';
import { RELEASES } from './releases';
import { SCREENSHOTS } from './media';
import { BASE_PATH, SITE_ORIGIN } from './site';

// Every app page is generated from one facts file. The glob keeps the list in
// step with the folder: adding src/data/facts/<slug>.json adds a page.
const factModules = import.meta.glob<{ default: AppFacts }>('./facts/*.json', { eager: true });

const PROFESSIONAL_TRACKS: ReadonlySet<string> = new Set([
  'professional-demo',
  'professional-preview',
  'professional-launch',
]);

const groupFor = (track: string): Group => (PROFESSIONAL_TRACKS.has(track) ? 'professional' : 'everyday');

const toCatalogApp = (facts: AppFacts): CatalogApp => {
  const release = RELEASES[facts.slug] ?? null;
  const path = `${BASE_PATH}${facts.slug}/`;
  const screenshot: Screenshot | null = SCREENSHOTS[facts.slug] ?? null;
  return {
    ...facts,
    status: release ? 'available' : 'in-development',
    release,
    group: groupFor(facts.track),
    icon: `${BASE_PATH}icons/${facts.slug}.png`,
    iconSmall: `${BASE_PATH}icons/${facts.slug}-112.png`,
    screenshot,
    path,
    url: new URL(path, SITE_ORIGIN).toString(),
  };
};

const byAvailabilityThenName = (a: CatalogApp, b: CatalogApp): number => {
  if (a.status !== b.status) return a.status === 'available' ? -1 : 1;
  return a.name.localeCompare(b.name, 'en');
};

export const CATALOG: readonly CatalogApp[] = Object.values(factModules)
  .map((module) => toCatalogApp(module.default))
  .sort(byAvailabilityThenName);

export const AVAILABLE = CATALOG.filter((app) => app.status === 'available');
// The app with the most tested release and its own guide leads the home page.
export const FEATURED = AVAILABLE.find((app) => app.slug === 'redline') ?? AVAILABLE[0];
export const PROFESSIONAL = CATALOG.filter((app) => app.status !== 'available' && app.group === 'professional');
export const EVERYDAY = CATALOG.filter((app) => app.status !== 'available' && app.group === 'everyday');

export const findApp = (slug: string): CatalogApp | undefined => CATALOG.find((app) => app.slug === slug);

// Up to three neighbours from the same group, for internal links between pages.
export const relatedApps = (app: CatalogApp, count = 3): readonly CatalogApp[] => {
  const sameGroup = CATALOG.filter((other) => other.slug !== app.slug && other.group === app.group);
  const start = sameGroup.findIndex((other) => other.name.localeCompare(app.name, 'en') > 0);
  const rotated = start === -1 ? sameGroup : [...sameGroup.slice(start), ...sameGroup.slice(0, start)];
  return rotated.slice(0, count);
};
