// Pure helpers for scripts/check-store.mjs, kept apart so tests can run them offline.

const ALLOWED_QUERY_PARAMS = new Set(['id', 'bundleId']);

export function buildLookupUrl(param, value) {
  if (!ALLOWED_QUERY_PARAMS.has(param)) {
    throw new Error(`Unsupported App Store lookup parameter: ${param}`);
  }
  const encoded = encodeURIComponent(String(value));
  return `https://itunes.apple.com/lookup?${param}=${encoded}&country=us&entity=macSoftware`;
}

export function compareRelease(slug, release, live, expectedBundleId) {
  if (!live) {
    return [`${slug}: listed as available, but App Store id ${release.appStoreId} is not on sale in the US.`];
  }
  const problems = [];
  if (expectedBundleId && live.bundleId !== expectedBundleId) {
    problems.push(
      `${slug}: bundle ID is "${live.bundleId}" on the store, expected "${expectedBundleId}".`,
    );
  }
  if (live.formattedPrice !== release.price) {
    problems.push(`${slug}: price is ${live.formattedPrice} on the store, ${release.price} on the site.`);
  }
  if (live.currency !== release.priceCurrency) {
    problems.push(
      `${slug}: currency is ${live.currency} on the store, ${release.priceCurrency} on the site.`,
    );
  }
  const sitePriceValue = String(release.priceValue ?? '');
  if (
    typeof live.price !== 'number' ||
    !Number.isFinite(live.price) ||
    !/^\d+(?:\.\d+)?$/.test(sitePriceValue) ||
    live.price !== Number(sitePriceValue)
  ) {
    problems.push(
      `${slug}: priceValue is ${live.price} on the store, ${release.priceValue} on the site.`,
    );
  }
  if (live.version !== release.version) {
    problems.push(`${slug}: version is ${live.version} on the store, ${release.version} on the site.`);
  }
  if (live.trackName !== release.storeName) {
    problems.push(`${slug}: name is "${live.trackName}" on the store, "${release.storeName}" on the site.`);
  }
  if (live.minimumOsVersion !== release.minimumMacOS) {
    problems.push(
      `${slug}: minimumOsVersion is ${live.minimumOsVersion} on the store, ${release.minimumMacOS} on the site.`,
    );
  }
  const storeLanguages = [...(live.languageCodesISO2A ?? [])].sort().join(' ');
  const siteLanguages = [...(release.languages ?? [])].sort().join(' ');
  if (storeLanguages !== siteLanguages) {
    problems.push(
      `${slug}: languages are "${storeLanguages}" on the store, "${siteLanguages}" on the site.`,
    );
  }
  return problems;
}
