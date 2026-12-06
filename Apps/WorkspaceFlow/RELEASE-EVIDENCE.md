# WorkspaceFlow release evidence

Local source commit `3c67b6f804ac7f6cb0bb91a963876c8eb99fc7be`; Apple Silicon Mac mini, macOS 27.2.1, Xcode 27.2 (27B52), unsigned Debug. The WorkspaceFlow XCTest target passed 4 frame-validation tests and the app built. No Accessibility-authorized window move, signed runtime, screenshot or human review is recorded.

| Gate | Status | Evidence |
|---|---|---|
| G01 | unknown | Pending exact-build validation |
| G02 | unknown | Pending exact-build validation |
| G03 | unknown | Pending exact-build validation |
| G04 | unknown | Pending exact-build validation |
| G05 | unknown | Pending exact-build validation |
| G06 | unknown | Pending exact-build validation |
| G07 | unknown | Pending exact-build validation |
| G08 | unknown | Pending exact-build validation |
| G09 | unknown | Pending exact-build validation |
| G10 | unknown | Pending exact-build validation |
| G11 | unknown | Pending exact-build validation |
| G12 | unknown | Pending exact-build validation |
| G13 | unknown | Pending exact-build validation |
| G14 | unknown | Pending exact-build validation |
| G15 | unknown | Pending exact-build validation |

Primary acceptance: Pure tests reject fully off-screen/invalid frames and allow ordinary/partially visible edge frames before Accessibility calls. On a signed development Mac, explicitly allow Accessibility; capture two regular app windows, move them, restore and independently measure frames. Deny/revoke permission, change display geometry, close/reopen windows, use duplicate titles, and test unsupported apps. Report partial outcomes without claiming all restored. G06/G07/G10/G15 remain unknown.

Release decision: BLOCKED until applicable hard gates pass. No customer data or invented results.
