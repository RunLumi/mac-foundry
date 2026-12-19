# Mac App Store upload path

The 14 commercial apps already have App Store Connect records. The Apps API does not create new records; Apple says to create them in App Store Connect. Apple documents the Build Uploads resources, while its upload guide also supports Transporter with App Store Connect API keys. This wrapper uses that API-keyed Transporter path for the binary; metadata/version updates and review submission remain separate API work. See [Apps API](https://developer.apple.com/documentation/appstoreconnectapi/apps), [Build Uploads](https://developer.apple.com/documentation/appstoreconnectapi/build-uploads), and [Apple's upload-builds guide](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds).

## Telemetry configuration before archiving

Before `python3 scripts/foundry.py archive <App> --team <TEAM>`, write the telemetry configuration with `TELEMETRY_ENDPOINT`, `TELEMETRY_KEY` and `TELEMETRY_KID` set in the environment:

```sh
python3 scripts/telemetry_config.py write
python3 scripts/telemetry_config.py check <App>
```

`write` creates the Git-ignored `Telemetry.local.xcconfig` and never prints the values. `archive` refuses to run without this configuration unless you pass `--without-telemetry`; such a build stores and sends nothing. See [TELEMETRY.md](TELEMETRY.md).

## Guarded binary upload

[`scripts/asc-upload-macos.sh`](../scripts/asc-upload-macos.sh) accepts one signed `.pkg` at a time. It requires an exact candidate QA JSON that passes `scripts/qa.py check`, a listing marked `Approved for submission`, and a verified package signature. It defaults to preflight-only. It never creates an app record or submits an app for review.

Preflight:

```sh
bash scripts/asc-upload-macos.sh \
  --app ClipFlow \
  --package /path/to/ClipFlow.pkg \
  --source-commit <full-source-sha> \
  --qa-evidence /path/to/clipflow-qa.json
```

Only after the archive is signed for the Mac App Store, the listing is approved, and every applicable hard gate passes:

```sh
export ASC_API_KEY_ID=<key-id>
export ASC_API_ISSUER_ID=<issuer-uuid>
bash scripts/asc-upload-macos.sh \
  --app ClipFlow \
  --package /path/to/ClipFlow.pkg \
  --source-commit <full-source-sha> \
  --qa-evidence /path/to/clipflow-qa.json \
  --upload
```

Transporter reads `AuthKey_<key-id>.p8` from its documented private-key directories. The wrapper also accepts repo-root `key-backup/AuthKey_<key-id>.p8`; that directory is Git-ignored and the file must be owner-only. For this path, the wrapper creates a short-lived `private_keys` symlink in a temporary directory for Transporter and removes it on exit; it never copies or prints key contents. Apple requires JWT authentication; the Issuer ID is not a private key. See [token generation](https://developer.apple.com/documentation/appstoreconnectapi/generating-tokens-for-api-requests) and the [Transporter guide](https://help.apple.com/itc/transporteruserguide/en.lproj/static.html).

An upload is not an App Review submission. API readback on 2026-12-07 confirmed 15 MAC_OS 0.1.0 versions in PREPARE_FOR_SUBMISSION with no builds. Fourteen commercial apps have synced en-US draft metadata and ACTIVE MAC_APP_STORE profiles matching their bundle IDs, linked to an existing team MAC_APP_DISTRIBUTION certificate. Profile backups are stored locally under the Git-ignored key-backup/profiles directory. The corresponding private distribution identities are not installed on this Mac; there is no signed package or candidate-specific QA JSON. Keywords, pricing, categories, screenshots, privacy labels, age ratings, localization and review notes remain incomplete. No app has been uploaded or submitted.
