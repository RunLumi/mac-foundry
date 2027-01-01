import type { CatalogApp } from '../data/types';

const MONTHS = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
] as const;

// "2026-12-19" -> "19 December 2026", without depending on the build machine's locale.
export const longDate = (iso: string): string => {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso);
  if (!match) throw new Error(`Expected an ISO date (YYYY-MM-DD), got "${iso}"`);
  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const check = new Date(Date.UTC(year, month - 1, day));
  if (
    check.getUTCFullYear() !== year ||
    check.getUTCMonth() !== month - 1 ||
    check.getUTCDate() !== day
  ) {
    throw new Error(`Invalid calendar date "${iso}"`);
  }
  return `${day} ${MONTHS[month - 1]} ${year}`;
};

// Clip to a word boundary so meta descriptions stay under the length search
// engines show, without cutting a word in half.
export const clip = (text: string, max = 158): string => {
  if (text.length <= max) return text;
  const cut = text.slice(0, max - 1);
  const lastSpace = cut.lastIndexOf(' ');
  return `${cut.slice(0, lastSpace > 0 ? lastSpace : cut.length).replace(/[,;:.\s]+$/, '')}…`;
};

// ["A", "B", "C"] -> "A, B and C"
export const listNames = (names: readonly string[]): string =>
  names.length < 2 ? names.join('') : `${names.slice(0, -1).join(', ')} and ${names.at(-1)}`;

const firstSentence = (text: string): string => {
  const match = /^(.+?[.!?])(\s|$)/.exec(text);
  return match ? match[1] : text;
};

export const appTitle = (app: CatalogApp): string => `${app.name} for Mac: ${app.tagline}`;

export const appDescription = (app: CatalogApp): string => {
  const lead = firstSentence(app.summary);
  const status = app.release
    ? `${app.release.price} one-time on the Mac App Store.`
    : 'In development, not yet available.';
  return clip(`${lead} ${status}`);
};

export const statusLabel = (app: CatalogApp): string =>
  app.release ? 'On the Mac App Store' : 'In development';

// Driven by an explicit flag, never by parsing the prose in privacy.network.
export const isOffline = (app: CatalogApp): boolean => !app.privacy.makesNetworkConnections;

export const worksOffline = (app: CatalogApp): string =>
  isOffline(app) ? 'Yes. It makes no network connections.' : app.privacy.offlineSummary ?? app.privacy.network;
