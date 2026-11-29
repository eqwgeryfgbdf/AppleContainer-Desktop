# Actual app media — 1.1.0

The current README and website screenshots were captured on **2026-11-29** from the installed **Container Desk 1.1.0, build 9**, on the developer's M4 Mac mini / macOS 26.7.1 / Apple Container 1.5.0. They are actual native SwiftUI windows, in English, at **1320×860**. All three README/website languages use these same reviewed captures with localized explanations.

| Asset | What it shows |
| --- | --- |
| `images/overview-1.1.0-en.png` | Real Mac specifications and live host/container usage. Counts include the host's existing workloads and the two temporary capture containers. |
| `images/containers-1.1.0-en.png` | Search filtered to the capture containers; one running web service selected with actual memory/CPU and a loopback published port, plus one stopped worker. |
| `images/create-1.1.0-en.png` | A downloaded Python image selected, CPU picker and memory slider/numeric input set to 768 MiB. The creation sheet was cancelled, not submitted. |
| `images/cli-projects-1.1.0-en.png` | Two containers created by the official CLI, carrying `com.docker.compose.project=cli-tutorial`, automatically recognized by the app. No Compose file was imported to produce this group. |
| `images/image-cleanup-1.1.0-en.png` | Actual Settings with automatic cleanup enabled, seven-day retention, protection explanation, last scan and app version 1.1.0. No cleanup/deletion action was invoked for the screenshot. |

The two capture containers reused the already downloaded `python:3.12-alpine` image. Only the web container was started (1 CPU, 256 MiB); the worker stayed stopped. Their random identifiers were scoped to this capture task. Both were removed afterward, and original container identities, states and image references were compared with the pre-capture inventory. No production workload was stopped, no image/model was downloaded and no persistent volume was created. The app's Traditional Chinese preference and empty container search were restored.

Host-name pixels are covered by opaque rectangles calculated from accessibility bounds. `scripts/redact-capture.swift` refuses missing masks or incompatible geometry. All other UI text, resource values and container states are unchanged screen pixels. Raw captures stayed outside the repository and were deleted after privacy checks and publication verification. Small accessibility metadata and verification logs remain outside the repository as capture evidence. The public [media manifest](images/media-1.1.0.json) records dimensions, version, mask counts and SHA-256 checksums. Website copies are byte-identical to the README assets.

The gallery supports five mouse/keyboard-selectable tabs, localized per-image instructions, full-size image links, mobile wrapping and Reduce Motion. Versioned image filenames prevent the old 0.2.0 captures being reused from browser/CDN caches. The replaced current-gallery assets were removed after checking repository references; historical versions remain available in Git history. The three old website image URLs redirect to their replacements so existing bookmarks keep working.

## Tutorial videos

The new [1.1.0 tutorial](video/1.1.0/README.md) contains three actual native operation clips, narration, subtitles, commands and protection explanations. It shows CLI project navigation, retention adjustment and pin/unpin; it does not execute cleanup deletion. The [90-second AI tutorial](video/README.md) remains a separate historical topic. That video uses earlier actual interface stills, narration and explanations. The historical 0.2.0 native walkthrough also remains historical evidence, not a 1.1.0 recording. Neither is attached to the 1.1.0 Release, whose only uploaded asset remains the DMG.

Screenshots document visible interactions on this one Mac; they do not certify clean installation, Gatekeeper/notarization, second-device behavior or seven elapsed days of cleanup. See [validation](QA_RESULTS.md) and the [CLI sync / cleanup guide](CLI_SYNC_AND_CLEANUP.md).
