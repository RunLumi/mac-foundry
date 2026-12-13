# Release queue (mac-improve cycle)

Release to sale is always the founder's step: every version below uses release type MANUAL.

| App | Version (build) | Review state | PRs | Founder action |
|---|---|---|---|---|
| Redline | 1.0.1 (3) | READY_FOR_SALE (read back 2026-12-13 10:37 +07) | #47 (features), #48 (bump) | None |
| ArchiveFlow | 0.1.0 (2) in review; improvements for 0.1.1 merged on main | WAITING_FOR_REVIEW since 2026-12-12 17:46 +07 (read back 2026-12-13 10:37) | mac-improve 20261213-1038 PR | None now. Next run: when 0.1.0 is approved or rejected, create 0.1.1 (MANUAL), bump build, upload, push localized listings from `Apps/ArchiveFlow/STORE-LISTING.md` (translations not native-reviewed) and submit. Release to sale stays with the founder |
| Billable | 1.0 (2) in review; improvements for the next version merged on main | WAITING_FOR_REVIEW since 2026-12-10 08:48 +07 (read back 2026-12-13 16:38) | mac-improve 20261213-1639 PR | None now. Next run: when 1.0 is approved or rejected, create the next version (MANUAL; 1.0.1 suggested), bump the build above 2, upload, push localized listings from `Apps/Billable/STORE-LISTING.md` (translations not native-reviewed; new keywords drop competitor names) and submit. Release to sale stays with the founder |
| ClipFlow | 0.1.0 (2) in review; improvements for 0.1.1 merged on main | WAITING_FOR_REVIEW since 2026-12-12 17:46 +07 (read back 2026-12-13 22:38) | mac-improve 20261213-2238 PR | None now. Next run: when 0.1.0 is approved or rejected, create 0.1.1 (MANUAL), bump the build above 2, upload, push localized listings from `Apps/ClipFlow/STORE-LISTING.md` (translations not native-reviewed) and recapture screenshots (the window footer and capture switch changed), then submit. Release to sale stays with the founder |

## Hard stops hit
- Redline's provisioning profile is not in `key-backup/profiles-current` (only in Xcode's Provisioning Profiles folder). The run signed with the Xcode copy rather than copying it. Founder: add `com.runlumi.redline.provisionprofile` to `key-backup/profiles-current` if `sign-mas.sh` should find it directly.
