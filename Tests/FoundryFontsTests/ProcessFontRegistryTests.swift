import Testing

/// Every test that registers fonts with CoreText or reads how an installed PostScript name resolves lives
/// under this suite. CoreText registration is process-global and Swift Testing runs top-level suites in
/// parallel, so a process-scope activation of a copied system font (ActivationTests) could otherwise make a
/// concurrent installed-name lookup resolve to the temporary copy instead of the system file.
/// `.serialized` applies to every nested suite, so these tests never overlap one another.
@Suite(.serialized) enum ProcessFontRegistryTests {}
