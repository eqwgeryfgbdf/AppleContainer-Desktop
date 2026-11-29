> 2026-10-18: The owner authorized a regular public 0.2.0 release and explicitly deferred second-Mac testing. Only the developer’s own Mac was used. This older record is preserved for traceability; its private/preview decision is no longer current. Unperformed gates remain unverified, not PASS. See [0.2.0 verification and limits](RELEASE_0.2.0_VALIDATION.md).
>
> 擁有者已決定公開 0.2.0 正式發行並暫不測試第二台 Mac；僅在自己的設備上測試。舊驗收標準保留供追溯，未執行項目不會改標通過。

# Current-source QA — 2026-10-17

This is a source/development-build record, not certification of the existing GitHub download. The repository remains private and the public release decision remains **NOT READY**.

## Environment and reproducibility

Apple Silicon Mac mini (M4, 16 GiB), macOS 26.7.1, Apple Container 1.5.0. Run the commands in [AUTOMATED_QA.md](AUTOMATED_QA.md). Tests use official Python/BusyBox/Distribution image fixtures, UUID resource names and explicit inventory comparisons. No user data is globally pruned; AI models are not installed.

The baseline revision before this work was local `5856d86bd97bc3d0c3ff93c6af0e3db5780c7399`, with tree `e59e83ecda0f6eadd2cb59ce60649fb042d7cfe7` (the same tree as GitHub main `4e441f2663f50bd0c2deef7a492869516e023e80`). The tests below exercise the changes delivered alongside this document. Raw logs and JSON/JUnit results are kept locally under `work/qa/final/` beside the checkout.

## Automated results

The full serial run `python3 scripts/qa.py --live --ui --report-dir ../work/qa/final` completed with **17 PASS, 0 FAIL and 5 explicit SKIP entries**. All executed suites passed, including exact before/after resource inventory comparison. The five skipped categories are clean-Mac install, real engine upgrade, private-registry success, manual accessibility acceptance and deferred AI models. The 60-minute stability gate is separately pending; it was not part of this run.

| Suite | Result | Seconds |
|---|---|---:|
| unit | PASS | 19.68 |
| creation-layout | PASS | 3.78 |
| motion | PASS | 6.71 |
| store-create | PASS | 2.82 |
| management | PASS | 24.06 |
| workflows | PASS | 39.7 |
| platform-files | PASS | 123.03 |
| conversion | PASS | 120.55 |
| resolved-compose | PASS | 121.93 |
| registry | PASS | 21.71 |
| snapshot | PASS | 47.21 |
| search | PASS | 8.92 |
| resource-batch | PASS | 2.77 |
| architecture | PASS | 11.45 |
| image-build-archive | PASS | 31.26 |
| native-ui | PASS | 69.05 |
| state-preservation | PASS | 0 |
| clean-mac-install | SKIP | 0 |
| real-core-upgrade | SKIP | 0 |
| private-registry-success | SKIP | 0 |
| accessibility-manual | SKIP | 0 |
| ai-models | SKIP | 0 |

Unit checks include 51 core/process checks, 35 management checks, 34 workflow checks, 13 simulated installer scenarios, 14 platform suites and completeness of 553 translation keys in all three languages. These counts are assertions/suites, not a percentage of application coverage. Installer simulations do not establish real installation or upgrade success.

## Security review and changes

A completed standard static/offline repository review of the baseline revision covered 102 of 103 tracked files; the binary icon was excluded from full code review. No critical or high-severity vulnerability was confirmed. Two medium-severity availability findings were accepted:

| Finding | Change in this candidate | Regression evidence |
|---|---|---|
| CWE-400: guest-controlled command stdout/stderr could exhaust host temporary storage or memory | General commands now use drained pipes with a 4 MiB budget per stream, termination on overflow/timeout and cancellation handling. | Small 5 MiB stdout/stderr fixtures and child cancellation/reaping checks pass. |
| CWE-409: guest file archives could expand beyond the received-data limit | Before host extraction, validate uncompressed tar headers, checksums, entries and allocation budget; reject compression, sparse metadata and size overrides. Limit: 4 GiB and 10,000 entries. | Ordinary/PAX long paths accepted; hostile-format/entry/metadata fixtures rejected. Real binary and directory transfer round trips pass. |

The sealed baseline scan is `1c78370b-aa05-4812-939b-83697e152f60`. It intentionally retains the original findings; the remediation and regression results are documented here rather than rewriting that historical report. This was not a live penetration test, and the fixes have not been represented as a second independent scan. Unsupported archive extensions are rejected safely and may require exporting a simpler ordinary tar archive.

Testing also exposed an operation-completion race: image pull could finish before refreshed image inventory was available to the next step. Completion now waits for inventory reconciliation. Older management assertions were updated to inspect the current wrapped error reason; real deletion protections continue to pass.

## Native UI and recording

The native test uses observable Accessibility elements plus actual keyboard/mouse events. It validates batch selection/filtering, search, double-click details, zoom commands, logs, file browsing, download-to-configuration, and navigation. The fixture containers are real and removed afterward.

An initial UI automation failure was caused by AX text assignment not delivering SwiftUI edit events; keyboard input fixed the harness. Native window resizing is verified against actual window bounds. These were not classified as app hangs. The earlier UI-001 discrete-slider layout fix remains separate and covered by native layout tests.

The successful recording repeats all **56 UI steps** and exports a **58.5-second, 1280×800 MP4** with Traditional Chinese captions, host-name masks and a development-preview footer. Only trailing idle footage is trimmed. Four full-resolution review frames and a five-second contact sheet were inspected; 58 one-second samples decoded successfully and OCR flagged no host name or `/Users/` path. OCR is supplementary and is not a privacy guarantee. Full manual playback remains required before public publication.

The first recording attempt was discarded by macOS when interrupted; the recorder now waits for its bounded 90-second capture to finish normally and verifies that a movie was saved. The successful rerun and annotation checks are recorded separately from the unified QA run. Standalone UI testing was then repeated from an empty container/image inventory: the helper downloaded its official Python fixture, all 56 steps passed, and exact empty inventory was restored afterward. A two-minute soak-helper smoke finished as `INCOMPLETE`, as designed; it does not pass the 60-minute gate.

Local deliverable: `outputs/qa-20261017/Container-Desk-Overview-zh-Hant.mp4` beside the checkout. SHA-256: `2fcb8e30e15a1e7ad815c70f64a9328cf682af416c234bd7316e82af87f40106`. Raw footage stays in the private local work directory; neither video nor existing GitHub Release assets was automatically published.

The disposable bootstrap builder and Python image were then removed, restoring the original empty container/image/volume inventory and the sole default network. The installed application bundle was compared byte-for-byte with the tested build and its ad hoc signature verified; the previous bundle was backed up. The tested executable SHA-256 is `f85f6eb14bc31726332f9248c9dac83e672c04d682f08dafa2edad4bdf53c0e8`.

## Remaining release gates

- Second clean Mac: actual downloaded DMG, first launch, official core installation, administrator cancel/retry and supported upgrade recovery.
- Successful authentication to a dedicated trusted HTTPS private registry (loopback push and negative authentication tests are automated).
- Full three-language/light/dark/window-size/VoiceOver/contrast acceptance, sidebar drag ordering and browser URL-opening checks.
- Full 60-minute stability/performance acceptance with navigation/refresh timing. The new soak script covers the idle process/CPU/RSS portion only.
- Candidate DMG/source pairing and release-asset verification after this commit is packaged and published.

AI deployment is deferred by request. The next model trial should use one small local model and measure memory/latency before broadening support.

## 2026-11-29 — 1.1.0 local build: CLI sync and image retention

- Native release build and strict ad-hoc signature verification passed on the developer's M4 Mac mini / macOS 26.7.1 / Apple Container 1.5.0. Installed `/Applications/Container Desk.app` is 1.1.0, build 9, connected to the engine; original Traditional Chinese/light preferences retained. Developer ID/notarization and second-Mac validation remain unavailable/deferred.
- `bash scripts/test.sh` passed all existing suites plus discovery/retention tests. Final localization validation: 743 keys across English, Simplified Chinese and Traditional Chinese. Targeted retention tests were rerun after final policy changes.
- `bash scripts/test-discovery-retention.sh --live-readonly`: 33 assertions; actual inventory had 2 discovered groups and 27 images, with 10 protected references. No mutations.
- `bash scripts/test-discovery-retention.sh --live-owned`: 38 assertions; unique tiny OCI fixture, real stopped CLI-labelled container, project recognition, in-use protection, isolated seven-day clock advance, exact fixture deletion and full original container/image-reference comparison passed. First attempt used 128 MiB, which this engine rejects; fixture was cleaned, then the test was corrected to 256 MiB and passed. No VM was started and no model downloaded.
- Native AX automation: 13 steps × 3 languages passed at 1320×860 (English) and 1100×700 (Chinese); an additional 10 steps verified project-to-container navigation and persistent keep/unkeep actions, restoring original pins. Installed-app smoke passed 9 steps. Its first click attempts failed to change the restored window's navigation; normalizing window size/position with the existing resize step made the same assertions pass. No root-cause claim for those initial clicks.
- First production retention scan deleted **zero** images and initialized grace-period observations. Seven-day expiration is tested using an isolated clock; seven wall-clock days have not elapsed. Normal cleanup runs hourly only while the app is open. External CLI use between refreshes/while closed and concurrent engine changes cannot be made atomic; documentation explains pins and this limitation.
- Cleanup completed for the exact test container/image, temporary OCI archive/journal and test executable. After installation verification, removed `work/feature-sync-cleanup/Container Desk.app`, `work/feature-sync-cleanup/Previous-installed-1.0.0.app` and superseded `installed-debug.png` (paths relative to the repository's parent). Neither app copy was running/open. The old installed Contents fully matched the retained verified 1.0.0 DMG; the new candidate fully matched installed 1.1.0 before removal.
- Retained `outputs/Container-Desk-1.0.0-arm64.dmg` as the single immediate release rollback installer: `hdiutil verify` passed, SHA-256 `7b7fed3817422de75a002a6531ce0a9be1bf7d0fab5e8aaf72ad9e4e3317e692`. Existing development build caches and earlier recovery/media materials were preserved. No SMB/NAS mount was present; historical backup migration/cleanup is unfinished, and no necessary backup originals were removed. Task logs/screenshots and installation comparison receipt remain under `work/feature-sync-cleanup/` for evidence (not committed).
- This work is a local version update; it does not change the published GitHub 1.0.0 release or website download links. See the three-language [CLI sync / cleanup guide](CLI_SYNC_AND_CLEANUP.md).

## 2026-11-29 — 1.1.0 public release and website

- Pushed release commit `c1c0110e3f11782e3fb553e1df5b402acd3bde91` and annotated tag `v1.1.0`. GitHub reported the repository's canonical name is now `eqwgeryfgbdf/AppleContainer-Desktop`; the existing `container-desk` repository URLs continue to redirect correctly.
- Published [1.1.0](https://github.com/eqwgeryfgbdf/AppleContainer-Desktop/releases/tag/v1.1.0) as the public latest release (`draft=false`, `prerelease=false`). The sole uploaded asset is `Container-Desk-1.1.0-arm64.dmg` (4,845,899 bytes). English, Traditional Chinese and Simplified Chinese notes, installation guidance, safety limits and tutorials are included in the release body. No test kit or manually uploaded source archive was attached.
- Repackaged from the release commit; `hdiutil verify`, read-only mount, version 1.1.0/build 9 and strict ad-hoc signature passed. The mounted DMG executable matches the already installed 1.1.0 binary. SHA-256: `4eb4da762a3361e5ae1eee16f7b0e8d3430f6e7ece72b45718f6d0cb01f5972d`. Downloaded the draft asset and matched its full checksum before publishing; GitHub's published asset digest agrees.
- Updated current three-language README/quick-start/CLI guides and website download buttons, version labels, guide links and release-note links. The local browser matrix passed 12 language/viewport cases plus tabs/keyboard, FAQ, image loading, exact download targets, no-JavaScript rendering and 404. Wrangler dry-run passed using the pinned 4.151.1 CLI; no dependency/runtime or production binding changes were made.
- Deployed existing Cloudflare Worker `container-desk-site`, custom domain `container.emo-lab.com`, version `bb57fa61-4510-4827-88ac-80d2b49abd88`. Production `/`, `/en/` and `/zh-Hans/` returned HTTP 200 and byte-for-byte matched local generated HTML; all nine download buttons target 1.1.0. Following the exact website download URL, including the repository rename redirect, returned HTTP 200 with 4,845,899 bytes. Production verification used HTTP/hash checks; the full browser viewport matrix ran locally.
- Cleanup: stopped only this task's Wrangler dev server on port 8796. Removed the verified duplicate DMG under `work/release-1.1.0/download-verification/`, the dry-run Worker bundle and three temporary live HTML copies after confirming no open handles. Paths are relative to the repository parent. Logs, checksum/source provenance and publication receipts are retained for verification; current 1.1.0 DMG/app, the verified 1.0.0 rollback DMG and development environment remain. NAS is still not mounted, so historical backup migration remains deferred; no necessary backup originals or unrelated containers were removed.

## 2026-11-29 — 1.1.0 README / website screenshots

- Captured five 1320×860 native windows from installed 1.1.0/build 9: Overview, Containers, Create, CLI Projects and Image Cleanup. Captures use actual host/engine values and the English UI; the three READMEs and website languages provide localized labels/instructions. The create sheet was cancelled after selecting a downloaded Python image and 768 MiB memory. The cleanup capture shows configuration and version, not a deletion result.
- CLI-created `cli-tutorial` project used two randomly named, task-owned containers: one 1 CPU/256 MiB loopback web service and one stopped worker. Initial captures were refined to show selected container details and a configured image. Both rounds removed their exact containers and checked original container identities/states/image references afterward. No image/model download or persistent volume creation occurred. Traditional Chinese preference and container search were restored.
- Host-name masks were derived from AX bounds; all five PNGs passed a pixel comparison proving no changes outside the opaque masks. OCR found no remaining host name and confirmed CLI grouping / cleanup evidence. Reviewed captures and SHA-256 provenance are in `docs/images/media-1.1.0.json`; website copies match exactly.
- Browser checks passed 12 language/viewport cases plus mouse/keyboard tabs, all five images, new captions, full-size links, mobile wrapping, no-JavaScript content and 404. Ten motion checks passed including rapid screenshot switching and dynamic Reduce Motion. Visually reviewed desktop cleanup and mobile CLI gallery captures. Wrangler dry-run passed with unchanged Worker bindings.
- Removed six superseded current-gallery assets after reference checks and stopping this task's local development server, which had retained an old image handle: `docs/images/{overview-en.png,containers-en.jpg,create-en.png}` and `website/public/assets/{overview.png,containers.jpg,create.png}`. They remain recoverable in prior Git commits. The historical `settings-en.jpg`, videos, current app/DMG, rollback installer and development dependencies are retained for their existing purposes. Capture logs and cleanup receipts are kept outside the repository under `work/media-1.1.0/` (relative to the repository parent).

- Published screenshot commit `62d7e6c` to GitHub main and deployed Cloudflare Worker version `43036770-e3a0-40b0-a381-94f451c34547`. All three live HTML pages match generated content after removing only Cloudflare's injected analytics beacon for comparison; live JS/CSS and all five PNGs match exact local bytes. GitHub's three READMEs and five screenshot files match the committed files. The three superseded website image URLs return 301 redirects to the new versioned assets. The final local browser run also passed these redirect assertions. Download links remain on the unchanged 1.1.0 DMG.
- After publication verification, stopped this task's second Wrangler dev server and removed five private raw captures, five redundant reviewed PNG copies, the two compiled redaction/verification helpers and the temporary Worker dry-run directory under `work/media-1.1.0/`. Exact-path/open-handle and checksum checks preceded deletion. Retained small metadata/logs, source capture scripts and two browser-review screenshots as evidence; no necessary backup or unrelated runtime was touched. This screenshot task has no remaining cleanup items or NAS migration requirement.

## 2026-11-29 — 1.1.0 tutorial video

- Recorded three original-speed native clips from installed 1.1.0/build 9: CLI-labelled project refresh/open, retention 7 → 8 → 7 days, and Keep image / Stop keeping image. Two exact task-owned stopped Python containers were created and deleted, with all original container configurations/states compared afterward. No VM or model was started/downloaded. The cleanup action was not invoked; no deletion history appeared. Original pins, retention, Traditional Chinese language and empty searches were restored. Initial setup attempts used English accessibility labels while the app was still Chinese; corrected labels passed before recording.
- Produced a 136-second 1920×1080/30 fps H.264 + AAC MP4 with seven embedded chapters, Traditional Chinese system-voice narration, 18 timed speech cues, three-language SRT/WebVTT, poster, transcript and publishing titles/descriptions/tags. Native clips were combined with command/rule explanation cards and the reviewed overview still. Native clip tails hold their last frame briefly; operations were not sped up. Output checksum/specs and limits are in `docs/video/1.1.0/verification.json`.
- Privacy checks sampled source operation clips every 0.25 seconds and the final output at 68 two-second points; no host-name prefix was detected. Reviewed composition snapshots, the final-video contact sheet and operation/ending frames. Full-file decode passed; audio mean −16.4 dB, peak −1.1 dB. No claim of a human full listening review. HyperFrames runtime/layout/motion/contrast checks passed; one reviewed lint warning concerns a logo reused in different scenes. Local font embedding was unavailable; system-rendered Chinese/Latin glyphs were visually checked.
- Website tests passed six video language/viewport cases (metadata, no autoplay, keyboard seeking/playback, all three 18-cue tracks), 12 layout cases, 10 motion cases and 11 locale scenarios. Added tested MP4 byte-range handling because Cloudflare static assets returned 200 for Range requests. Single/suffix/open/clamped ranges, validators, HEAD, malformed/multiple range fallback and unsatisfiable ranges are covered. Local HTTP 206 delivers the exact requested bytes. No Safari or second-device acceptance claim.

- Published media commit `6284688` to GitHub main and Cloudflare Worker version `0e4fe5e3-95aa-41c6-94f2-731d1ccb849b`. All three live HTML pages match generated content after excluding Cloudflare's injected analytics beacon; JS/CSS, the full 11,918,666-byte MP4, cover and three subtitle files match local hashes. Live prefix/suffix range requests return exact bytes with 206; HEAD and all three GitHub README files were verified. Six Chrome video language/viewport cases also passed against the public domain. The first live playback test used a brittle 500 ms buffering delay; changed it to wait for actual decoded playback, then all six passed. The public 1.1.0 Release still contains only its DMG.
- Cleanup: removed the two exact stopped capture containers earlier and restored settings. After live verification and matching encoded audio/video stream hashes, removed 43 task-only artifacts: three private raw MOVs, 18 intermediate AIFFs, the redundant unchaptered MP4 master, two compiled helpers, unused scaffold, snapshot directory, temporary Worker bundle, rebuildable editor state and 15 redundant frame exports. The precise receipt is under `work/video-1.1.0/artifact-cleanup.json` relative to the repository parent. Stopped this task's local server. Retained the final downloadable MP4, redacted source clips/voice assets, subtitles/poster/publishing files, small logs and selected review frames. The earlier AI-specific tutorial remains historical reference, not the primary promoted video. No necessary backup required NAS migration; no task cleanup remains.
