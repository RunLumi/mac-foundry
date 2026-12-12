# App Store Privacy Answers — Draft

**Status:** Internal candidate only. Nothing in this file has been entered or published in App Store Connect. Confirm the complete data flow and third-party components before using these answers.

## Candidate response

For each of the 15 app records, the candidate answer is: **“No, we do not collect data from this app.”** Apple defines collection for this label around transmitting data off device in a way that lets the developer or a partner access it beyond servicing the request. Local-only processing does not meet that definition. See [Apple's App Privacy details](https://developer.apple.com/app-store/app-privacy-details/).

The candidate applies to ArchiveFlow, ClipFlow, CutFast, LegalBinder, PhotoTidy, PrintPreflight, PrivateScribe, QuietWeb, Reclaim, Reference, ScreenText, ShareReady, StageCue, VoiceLocal, and WorkspaceFlow. QuietWeb includes its Safari content-blocker extension.

## Evidence and limits

- All 16 bundled privacy manifests (15 app targets and the QuietWeb extension) parse and declare tracking false, no collected data types, no tracking domains, and no required-reason API categories.
- The root Swift package has no external package dependencies. A static source scan found no common URL session, network client, analytics, or crash-reporting APIs, and no network client/server entitlements.
- These checks are static. They do not prove runtime network behavior, discover every embedded binary, or independently confirm all service-provider practices. The signed binaries have not passed clean-Mac network-egress testing. Review every bundled component and any service partner before publishing these answers.

## App Store Connect action

Apple's documented flow is in App Store Connect: open **App Privacy**, choose whether the app or its partners collect data, answer any data-type questions, and save or publish the response. See [Manage app privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/). This is a draft for that review; no App Store Connect data was changed here.
