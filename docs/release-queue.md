# Release queue (mac-improve cycle)

Release to sale is always the founder's step: every version below uses release type MANUAL.

| App | Version (build) | Review state | PRs | Founder action |
|---|---|---|---|---|
| Redline | 1.0.1 (3) | READY_FOR_SALE (read back 2026-12-13 10:37 +07) | #47 (features), #48 (bump) | None |
| ArchiveFlow | 0.1.0 (2) in review; improvements for 0.1.1 merged on main | WAITING_FOR_REVIEW since 2026-12-12 17:46 +07 (read back 2026-12-13 10:37) | mac-improve 20261213-1038 PR | None now. Next run: when 0.1.0 is approved or rejected, create 0.1.1 (MANUAL), bump build, upload, push localized listings from `Apps/ArchiveFlow/STORE-LISTING.md` (translations not native-reviewed) and submit. Release to sale stays with the founder |
| Billable | 1.0 (2) in review; improvements for the next version merged on main | WAITING_FOR_REVIEW since 2026-12-10 08:48 +07 (read back 2026-12-13 16:38) | mac-improve 20261213-1639 PR | None now. Next run: when 1.0 is approved or rejected, create the next version (MANUAL; 1.0.1 suggested), bump the build above 2, upload, push localized listings from `Apps/Billable/STORE-LISTING.md` (translations not native-reviewed; new keywords drop competitor names) and submit. Release to sale stays with the founder |
| ClipFlow | 0.1.0 (2) in review; improvements for 0.1.1 on PR #53 | WAITING_FOR_REVIEW since 2026-12-12 17:46 +07 (read back 2026-12-14 04:38) | #53 (Clear menu replaced by two buttons on 2026-12-14 after the audit failure) | None now. Next run: merge #53 when CI is green; when 0.1.0 is approved or rejected, create 0.1.1 (MANUAL), bump the build above 2, upload, push localized listings and submit |
| CutFast | 0.1.0 (2) in review; improvements for 0.1.1 on the mac-improve 20261214-0446 PR | WAITING_FOR_REVIEW since 2026-12-12 17:46 +07 (read back 2026-12-14 04:38) | mac-improve 20261214-0446 PR | None now. Next run: when 0.1.0 is approved or rejected, create 0.1.1 (MANUAL). Build 3 was already uploaded on 2026-12-12 (VALID, unattached), so the bump must be **4 or higher**. Upload, push localized listings from `Apps/CutFast/STORE-LISTING.md` (translations not native-reviewed; draft name "CutFast: Trim Clips" is optional), recapture screenshots and submit. Release to sale stays with the founder |

## Hard stops hit
- Redline's provisioning profile is not in `key-backup/profiles-current` (only in Xcode's Provisioning Profiles folder). The run signed with the Xcode copy rather than copying it. Founder: add `com.runlumi.redline.provisionprofile` to `key-backup/profiles-current` if `sign-mas.sh` should find it directly.
