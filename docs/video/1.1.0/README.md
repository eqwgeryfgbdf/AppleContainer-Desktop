# Container Desk 1.1.0 — CLI sync & image cleanup

[Watch on the website / 官網觀看 / 官网观看](https://container.emo-lab.com/#tutorial) · [Download MP4](https://container.emo-lab.com/media/Container-Desk-1.1.0-Tutorial.zh-Hant.mp4)

[![1.1.0 tutorial](poster.jpg)](https://container.emo-lab.com/#tutorial)

**02:16 · 1920×1080 · 30 fps · Traditional Chinese narration · English app UI**

Three real native operation clips: open a CLI-labelled project, change retention from 7 to 8 and back to 7 days, and keep/unkeep an image. Edited with instructional command/rule cards and the reviewed 1.1.0 overview still. The short final holds preserve the last captured frame; operations play at original speed. This is not a continuous installation or cleanup-deletion recording. No images/models were downloaded or VMs started. Two stopped task containers were removed, existing container configurations/states compared, and original pin/language/search/retention settings restored.

三段 1.1.0 實機操作：CLI 專案開啟容器、7 → 8 → 7 天保留期、保留與取消保留映像檔。繁中旁白與畫面字幕，搭配指令及規則說明卡。影片只展示清理設定，不刪除既有映像，也不代表七天到期或第二台 Mac 測試。

三段 1.1.0 实机操作：CLI 项目打开容器、调整保留期、保留和取消保留映像。繁体中文旁白及画面字幕，另附三语字幕。清理部分仅展示设置，未删除现有映像。

## Chapters

```text
00:00 Introduction
00:10 CLI labels
00:33 Project sync
00:55 Cleanup settings
01:17 Keep an image
01:39 Timing and protections
02:01 Download / get started
```

## Files

- [MP4](Container-Desk-1.1.0-Tutorial.zh-Hant.mp4) · [Poster](poster.jpg)
- Subtitles: [English SRT](Container-Desk-1.1.0.en.srt) / [VTT](Container-Desk-1.1.0.en.vtt), [繁體 SRT](Container-Desk-1.1.0.zh-Hant.srt) / [VTT](Container-Desk-1.1.0.zh-Hant.vtt), [简体 SRT](Container-Desk-1.1.0.zh-Hans.srt) / [VTT](Container-Desk-1.1.0.zh-Hans.vtt)
- [Script outline](OUTLINE.zh-Hant.md) · [Transcript in three languages](TRANSCRIPT.md)
- [Titles, descriptions, chapters and tags](PUBLISHING.md) · [Machine-readable metadata](publishing.json)
- [Detailed CLI / cleanup guide](../../CLI_SYNC_AND_CLEANUP.md)

## Try the CLI example

Use the same local Apple Container engine as the app. Download `docker.io/library/python:3.12-alpine` first if needed; the recording reused an existing image. Pick names that do not already exist:

```sh
container create --name tutorial-web \
  --label com.docker.compose.project=video-tutorial \
  --label com.docker.compose.service=web \
  --cpus 1 --memory 256M \
  -- docker.io/library/python:3.12-alpine sleep 3600
container create --name tutorial-worker \
  --label com.docker.compose.project=video-tutorial \
  --label com.docker.compose.service=worker \
  --cpus 1 --memory 256M \
  -- docker.io/library/python:3.12-alpine sleep 3600
```

Open **Projects → video-tutorial**, refresh if needed, then choose **Open container**. These containers are stopped; no VM starts. Docker Desktop uses another engine and requires migration/import first. To remove only your two stopped examples after checking they are no longer needed:

```sh
container delete -- tutorial-web tutorial-worker
```

Cleanup counts from **first observed non-use**, not image creation. It runs hourly while the app is open; containers including stopped ones, registered projects, recovery images and pins are protected. Pin local-only images or images used by external tools. See the detailed guide for observation gaps and protection limits.

## Reproduce

The source composition, redacted native clips and locally generated narration are in [source](source/). On macOS with Chrome, Node.js 22+, FFmpeg/FFprobe and system fonts:

```sh
cd docs/video/1.1.0/source
npx hyperframes@0.8.192 check
npx hyperframes@0.8.192 render --output ../Container-Desk-1.1.0-Tutorial.zh-Hant.mp4 --fps 30 --quality high --workers 2 --strict
```

GSAP 3.14.2 is loaded from jsDelivr for rendering. Meijia narration uses the installed macOS system voice; no voice model was downloaded. The published MP4 is optimized for progressive web playback. This documentation video is not a Release attachment; Releases remain DMG-only. The earlier Hugging Face tutorial remains available separately as historical topic-specific material.
