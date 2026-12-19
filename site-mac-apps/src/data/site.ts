// Site-wide facts. The publisher and support links are the ones on the
// App Store listing for Redline; keep them in step with App Store Connect.

export const SITE_NAME = 'RunLumi Mac apps';
export const BRAND = 'RunLumi';
export const SITE_ORIGIN = 'https://runlumi.app';
export const BASE_PATH = '/mac-apps/';
export const HOME_URL = new URL(BASE_PATH, SITE_ORIGIN).toString();

export const PUBLISHER = {
  name: 'Cloudjet Solutions Pte. Ltd.',
  url: 'https://cjs.vn/',
  supportUrl: 'https://cjs.vn/mac-app-support/',
  privacyUrl: 'https://cjs.vn/mac-app-privacy/',
} as const;

export const SAME_AS: readonly string[] = [
  'https://github.com/RunLumi',
  'https://www.linkedin.com/company/lumi-ai-workspace/',
];

// The date the page content was last reviewed against the product docs.
// Update it whenever facts files or releases change.
export const CONTENT_UPDATED = '2026-12-19';

export const HOME_TITLE = 'Mac apps that work offline | RunLumi';
export const HOME_DESCRIPTION =
  'Mac apps that work on your files offline: compare contracts, Bates-number exhibits, fill PDF forms. Redline is on the Mac App Store; others are in development.';
