import type { Release } from './types';
import data from './releases.json';

// Release facts live in releases.json so the store check, the share-image
// script and the tests read the same data without parsing TypeScript.
export const RELEASES: Readonly<Record<string, Release>> = data.releases as Record<string, Release>;
export const BUNDLE_IDS: Readonly<Record<string, string>> = data.bundleIds;
