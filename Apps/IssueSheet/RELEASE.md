# Issue Sheet release gate

- [ ] Product-specific acceptance and adversarial fixtures pass
- [ ] macOS 15+ compatibility and actual hardware benchmarks
- [ ] VoiceOver, keyboard, light/dark, offline, cancellation
- [ ] Signed build and sandbox/permissions test on clean Mac
- [ ] Privacy manifest and claims audit (including required-reason APIs)
- [ ] App icon, listing, support, privacy policy and pricing
- [ ] StoreKit Pro unlock (needs authorization): purchase, Restore Purchases, revocation and fail-open-to-free tests
- [ ] Real practice exports from Archicad, Vectorworks and Revit: false "Changed" rate measured
- [ ] Human release approval and signed artifact rollback

## Master QA

- [ ] Generate candidate JSON using scripts/qa.py template; complete the applicable master rubric (G01–G15, Q01–Q08 and product cases).
- [ ] Run native XCUIAutomation smoke and primary workflow regression tests; link actual xcresult, logs, screenshots and independent output checks.
- [ ] Run scripts/qa.py check with exact source commit and actual candidate artifact; independent reviewer validates evidence and confirms no critical/high defects.
- [ ] Human release approval separate from QA; Maestro web report smoke does not certify native app behavior.
