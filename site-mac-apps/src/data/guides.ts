import { BASE_PATH, SITE_ORIGIN } from './site';

// Task guides. Each answers one real question with the shipping build's own
// controls and links to the app that does the job. Add a guide only when it
// carries original, tested steps; never one page per keyword variant.
export interface Guide {
  readonly slug: string;
  readonly app: string;
  readonly title: string;
  readonly description: string;
  readonly path: string;
  readonly url: string;
  readonly published: string;
  readonly updated: string;
}

const guide = (fields: Omit<Guide, 'path' | 'url'>): Guide => {
  const path = `${BASE_PATH}guides/${fields.slug}/`;
  return { ...fields, path, url: new URL(path, SITE_ORIGIN).toString() };
};

export const GUIDES: readonly Guide[] = [
  guide({
    slug: 'compare-pdf-and-word-documents-on-mac',
    app: 'redline',
    title: 'How to compare a PDF with a Word document on a Mac',
    description:
      'Compare a contract draft that arrived as a PDF with one in Word, on your Mac, without uploading either file. Steps, shortcuts and the limits to check.',
    published: '2026-12-19',
    updated: '2026-12-19',
  }),
];
