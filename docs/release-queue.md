# Release queue (mac-improve cycle)

Release to sale is always the founder's step: every version below uses release type MANUAL.

| App | Version (build) | Review state | PRs | Founder action |
|---|---|---|---|---|
| Redline | 1.0.1 (3) | Submitted to App Review 2026-12-13 (see SESSION-LOG for the submission ID) | #47 (features), bump PR | When approved (PENDING_DEVELOPER_RELEASE), release in App Store Connect if wanted |

## Hard stops hit
- Redline's provisioning profile is not in `key-backup/profiles-current` (only in Xcode's Provisioning Profiles folder). The run signed with the Xcode copy rather than copying it. Founder: add `com.runlumi.redline.provisionprofile` to `key-backup/profiles-current` if `sign-mas.sh` should find it directly.
