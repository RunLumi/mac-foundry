// Shapes for the product facts that drive every page on this site.
// Facts live in src/data/facts/<slug>.json and are drawn from each app's
// PRODUCT.md, entitlements, project.yml and shipped localizations. Release
// facts (price, store link, version) live only in releases.ts.

export interface Alternative {
  readonly name: string;
  readonly what: string;
  readonly gap: string;
  readonly source: string;
  readonly checked: string | null;
}

export interface Faq {
  readonly q: string;
  readonly a: string;
}

export interface AppFacts {
  readonly slug: string;
  readonly name: string;
  readonly storeName: string | null;
  readonly subtitle: string | null;
  readonly track: string;
  readonly primaryQuery: string | null;
  readonly tagline: string;
  readonly job: string;
  readonly summary: string;
  readonly audience: readonly string[];
  readonly inputs: readonly string[];
  readonly outputs: readonly string[];
  readonly steps: readonly string[];
  readonly features: readonly string[];
  readonly privacy: {
    readonly processing: string;
    readonly network: string;
    readonly account: string;
    readonly permissions: readonly string[];
    /** False only when the entitlements and source show no network use at all. */
    readonly makesNetworkConnections: boolean;
    /** Short answer for the fact sheet when the app uses the network at all. */
    readonly offlineSummary?: string;
  };
  readonly requirements: {
    readonly macOS: string | null;
    readonly languages: readonly string[];
  };
  readonly limits: readonly string[];
  readonly alternatives: readonly Alternative[];
  readonly difference: string | null;
  readonly faqs: readonly Faq[];
  readonly sources: readonly string[];
}

export type ReleaseStatus = 'available' | 'in-development';

export interface Release {
  readonly status: 'available';
  readonly appStoreId: string;
  readonly appStoreUrl: string;
  readonly storeName: string;
  readonly price: string;
  readonly priceValue: string;
  readonly priceCurrency: string;
  readonly version: string;
  readonly minimumMacOS: string;
  readonly firstReleased: string;
  readonly checked: string;
  /** Commit the version on sale was built from, when it is recorded. */
  readonly sourceCommit?: string;
  /** The store's language codes; the store check compares them. */
  readonly languages: readonly string[];
  /** Merged work the version on sale lacks. Tests keep it off the app's page. */
  readonly notInThisVersion: readonly string[];
}

export interface Screenshot {
  readonly src: string;
  /** 800 px copy plus the full-size file, for <img srcset>. */
  readonly srcset: string;
  readonly width: number;
  readonly height: number;
  readonly alt: string;
}

export type Group = 'professional' | 'everyday';

export interface CatalogApp extends AppFacts {
  readonly status: ReleaseStatus;
  readonly release: Release | null;
  readonly group: Group;
  readonly icon: string;
  /** 112 px copy of the icon for lists, shown at 48-56 px. */
  readonly iconSmall: string;
  readonly screenshot: Screenshot | null;
  readonly url: string;
  readonly path: string;
}
