import type { Screenshot } from './types';

// Captures of real builds with synthetic data, copied from Apps/<App>/screenshots
// or Apps/<App>/DesignAssets and resized to 1440 px wide JPEG. Icons in
// public/icons come from each app's AppIcon.appiconset. The -800.jpg and
// -112.png copies come from scripts/resize-images.sh. Only add a capture that
// shows a shipped or current build: no mockups, no system dialogs.
const shot = (slug: string, width: number, height: number, alt: string): Screenshot => ({
  src: `/mac-apps/shots/${slug}.jpg`,
  srcset: `/mac-apps/shots/${slug}-800.jpg 800w, /mac-apps/shots/${slug}.jpg ${width}w`,
  width,
  height,
  alt,
});

export const SCREENSHOTS: Readonly<Record<string, Screenshot>> = {
  redline: shot(
    'redline',
    1440,
    900,
    'Redline comparing original.pdf with revised.docx: a services agreement with a replaced fee term struck through and underlined, a deleted clause, an inserted insurance clause and a moved paragraph, each numbered in the margin notes.',
  ),
  legalbinder: shot(
    'legalbinder',
    1440,
    900,
    'LegalBinder with twelve synthetic exhibits labelled A to L, the first exhibit page previewed, and an export plan using the Bates prefix SMITH starting at 1.',
  ),
  formmerge: shot(
    'formmerge',
    1440,
    900,
    'FormMerge mapping the fillable fields of a PDF template to spreadsheet columns, previewing row 1 of 20 filled into the form.',
  ),
  billable: shot(
    'billable',
    1440,
    900,
    'Billable showing 60 imported time entries for a fictitious client, grouped by project into a draft invoice with hours, rates and amounts.',
  ),
  typecase: shot(
    'typecase',
    1440,
    900,
    'Typecase listing ten font faces from four families with specimen text, style, PostScript name and file, with filters for family, style, project and licence.',
  ),
  draw: shot(
    'draw',
    1440,
    859,
    'Draw showing a schedule of values for a synthetic mechanical contract, with this period, stored materials, percent complete and a current payment due of $116,482.50.',
  ),
  parity: shot(
    'parity',
    1440,
    996,
    'Parity listing twelve findings in an English to German XLIFF file, including a number mismatch, a missing tag, an untranslated segment and inconsistent targets.',
  ),
  traverse: shot(
    'traverse',
    1440,
    927,
    'Traverse plotting a synthetic metes-and-bounds description beside its text, reporting that the figure does not close within 1:10,000 and suggesting a swapped bearing on call 3.',
  ),
};
