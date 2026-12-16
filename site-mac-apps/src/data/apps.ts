// Facts about each app come from the product docs in Apps/<name>/PRODUCT.md.
// Every app is in development. Do not add a price, release date or download
// link here until a release is approved and its evidence is recorded.

export interface MacApp {
  readonly slug: string;
  readonly name: string;
  readonly job: string;
}

export const APPS: readonly MacApp[] = [
  {
    slug: 'archiveflow',
    name: 'ArchiveFlow',
    job: 'Create a portable ZIP, or inspect a folder\'s contents without opening them.',
  },
  {
    slug: 'clipflow',
    name: 'ClipFlow',
    job: 'Recover recently copied text from an explicit, temporary clipboard history.',
  },
  {
    slug: 'cutfast',
    name: 'CutFast',
    job: 'Export a selected time range from a video using passthrough, without re-encoding.',
  },
  {
    slug: 'phototidy',
    name: 'PhotoTidy',
    job: 'Find exact duplicate images in a folder you choose, and review the redundant copies.',
  },
  {
    slug: 'quietweb',
    name: 'QuietWeb',
    job: 'Make YouTube less distracting in Safari, with no account and no traffic proxy.',
  },
  {
    slug: 'reclaim',
    name: 'Reclaim',
    job: 'Find the largest files inside a folder you explicitly select.',
  },
  {
    slug: 'screentext',
    name: 'ScreenText',
    job: 'Extract editable text from a screenshot or still image on this Mac.',
  },
  {
    slug: 'shareready',
    name: 'ShareReady',
    job: 'Create a new JPEG that fits an explicit upload or attachment size budget.',
  },
  {
    slug: 'voicelocal',
    name: 'VoiceLocal',
    job: 'Turn a short imported audio file into an editable transcript using on-device speech recognition.',
  },
  {
    slug: 'workspaceflow',
    name: 'WorkspaceFlow',
    job: 'Capture and reapply the positions and sizes of eligible running app windows.',
  },
];

export const SITE_NAME = 'RunLumi';
export const SITE_ORIGIN = 'https://runlumi.app';
export const PAGE_PATH = '/mac-apps/';
export const PAGE_TITLE = 'Mac apps by RunLumi | Small utilities in development';
export const PAGE_DESCRIPTION =
  'Ten small, single-purpose Mac utilities from RunLumi, in development. Each one does one ordinary job on your Mac. None is available to download yet.';
