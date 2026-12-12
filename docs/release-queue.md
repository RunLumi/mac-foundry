# Release queue (mac-improve cycle)

Release to sale is always the founder's step: every version below uses release type MANUAL.

| App | Version (build) | Review state | PRs | Founder action |
|---|---|---|---|---|
| Redline | 1.0.1 (3) | WAITING_FOR_REVIEW since 2026-12-13 00:48 +07 (submission 7ec37f17-e5c7-4153-bf50-fa06204b9c5c) | #47 (features), #48 (bump) | When approved (PENDING_DEVELOPER_RELEASE), release in App Store Connect if wanted |

## Hard stops hit
- Redline's provisioning profile is not in `key-backup/profiles-current` (only in Xcode's Provisioning Profiles folder). The run signed with the Xcode copy rather than copying it. Founder: add `com.runlumi.redline.provisionprofile` to `key-backup/profiles-current` if `sign-mas.sh` should find it directly.
