# ShareReady — product hypothesis

Track: $9.99 lifetime consumer utilities; engineering preview, no billing or release approval. Working name, ASO and trademark not verified. See [research](../../docs/research/LIFETIME-UTILITY-OPPORTUNITIES-2026-12-06.md).

Packaging: one app, free tier plus in-app Pro unlock, not separate Free and Pro apps. See [pricing model](../../docs/PRICING-MODEL.md).

## Buyer and job
Create a new JPEG that fits an explicit upload or attachment budget. Target ordinary Mac users with a high-intent, occasional need. Validate willingness to pay against built-in/free substitutes before broadening scope.

## Current source scope
Image-to-JPEG, image-only PDF (1–30 pages) and lossy MP4 (up to 5 minutes; source capped at 512 MiB) attempt a selected byte limit. JPEG is decoded after encoding. Generated PDFs reopen and check page count, then appear in a native, read-only continuous-page preview; saving requires explicit image-only consent and a separate acknowledgement that every page was reviewed. This preview permits visual inspection but does not prove fidelity. Synthetic PDF tests check page count, geometry, byte ceiling and unchanged source hash; they do not verify page appearance against the input. Video readback checks the byte limit, duration, video track and retention of any source audio track. An in-app native player lets the user review the encoded picture and sound before saving. A synthetic H.264 plus WAV fixture checks output size/duration, one decoded video frame, an audio sample and unchanged source hash; this does not establish perceptual fidelity or broad codec support. The output stays in a permission-restricted temporary directory while the result is open and is removed on reset or window close. On the next launch, ShareReady removes marked preview jobs only after confirming that the recorded owner process is inactive and the folder, marker, and regular output files match the allowlist. A dismissible notice explains that the temporary preview was discarded and the source remains unchanged. Active jobs and malformed, unknown, or symlinked entries are retained. Failed attempts use descriptor-anchored cleanup; compression stops if cleanup cannot verify ownership and rechecks the job before each export and after AVFoundation completes, before readback or publication. AVFoundation accepts a file URL rather than the open directory descriptor, so same-user path-swap immunity is not claimed. Actual force-quit/relaunch behavior is not yet tested. No batch workflow.

## Acceptance
Verify image quality/orientation, PDF page appearance against the source and video playback/audio/duration independently; exact byte budget and unchanged source for each; test permission, disk and cancellation. The PDF preview and synthetic geometry test do not establish visual fidelity or accessibility.

First launch gate: 100 organic paid purchases in 30 days is a provisional target, not an estimate. Test qualified demo traffic and paid intent before shipping; record refunds, conversion and support. No payment collection until approved.

Implementation update (mac-improve 20261216-0140): added a ShareReady menu for switching Image/PDF/Video, localized the host chrome, recovery notice and readback summaries in nine languages, and added accessible labels for image/video previews and the read-only PDF page preview. Byte-limit, PDF consent/review gate, video preview and temporary-file lifecycle rules are unchanged; signed runtime, real-media fidelity and local-language review remain unverified.

Implementation update (mac-improve 20261220-1039): drop an image onto the Image station, custom byte limit in KB/MB (20 KB–100 MB), "N% smaller" readout, ⌘Return/⌘S, save names derived from the source in all three stations, and nl/pl/sv/tr (13 languages). Byte-limit, review-gate and temporary-file rules are unchanged; runtime UI, real-media fidelity and native-language review remain unverified.
