# CLI project sync and automatic image cleanup

[English](CLI_SYNC_AND_CLEANUP.md) · [繁體中文](CLI_SYNC_AND_CLEANUP.zh-Hant.md) · [简体中文](CLI_SYNC_AND_CLEANUP.zh-Hans.md)

Available in [Container Desk 1.1.0](https://github.com/eqwgeryfgbdf/container-desk/releases/tag/v1.1.0).

## CLI → app

The app reads the same local **Apple Container** engine as the `container` CLI, including stopped containers. While connected and idle, its normal refresh loop runs about every five seconds (long engine operations can delay it). Use **⌘R** to refresh manually. No re-import is required to see CLI changes.

In **Projects**, the project picker combines imported projects with runtime discovery:

- `app.containerdesk.project`: app ownership ID; matches an imported project without duplicating it. An optional `app.containerdesk.project.name` label supplies a display name.
- `com.docker.compose.project`: a project label supplied to Apple Container via CLI; services sharing the value appear together.
- No project label: containers sharing a custom network appear in a clearly marked inferred group. A container on several custom networks may appear in several groups. Default/host/none networks do not imply a project.
- Everything else appears under **Standalone containers**.

Example using an image already downloaded locally:

```sh
container create --name my-web \
  --label com.docker.compose.project=my-site \
  --label com.docker.compose.service=web \
  --cpus 1 --memory 256M \
  docker.io/library/nginx:alpine
```

Open **Projects → my-site → Open container** to manage it. Normal start/stop/remove operations remain explicit. Discovery does not recover a missing Compose file, execute label-supplied paths, take ownership of foreign resources, or enable bulk deployment on an inferred group. Import the project's source file to use supported Compose deployment actions. Projects in a separate Docker Desktop daemon require the existing Docker conversion/import workflow; this feature reads Apple Container, not another engine.

## Seven-day retention

**Settings → Automatic image cleanup** is enabled by default with a **7-day** retention period (adjustable 1–365 days). The app checks hourly while open; **Check and clean eligible images now** applies the same retention and safety checks immediately. Closing the app stops automatic checks; no background daemon is installed.

An image starts its grace period when this version first observes it unused, regardless of its creation date. Observed reuse clears the timer. A changed tag/digest or variant set starts a new period. The journal persists across app restarts; elapsed calendar time counts, but the app cannot observe brief external use entirely between refreshes or while it is closed. Pin anything needed by an external workflow.

The cleanup protects:

- images referenced by **running or stopped containers**;
- image references in registered, readable project definitions;
- app image-update recovery tags and rollback receipts;
- **Keep image** selections (available in Images row actions/context menu);
- other tags and platform variants sharing any protected digest.

Unpinning starts a new grace period. Recovery tags stay protected independently of manual pins. Old images qualify only if unused and unprotected; version names and creation dates alone never authorize deletion. Containers, writable layers, volumes and BuildKit cache are not cleaned by this feature.

Before each exact `container image delete -- <reference>` call, the app re-reads images, all containers, project definitions and recovery history. Inventory/schema errors, unreadable project files, corrupt state, failed journal writes or an active BuildKit service pause cleanup. No `--all`, `--force` or global prune is used. CLI operations can still race between checking and deleting; avoid retagging/building images concurrently with a cleanup pass. No cross-process engine lock is available.

Settings show the latest scan and up to 50 successful removals. State is stored privately in `~/Library/Application Support/ContainerDesk/image-retention.json`. A corrupt file is preserved and pauses cleanup; restore a valid copy rather than editing timestamps. Pin/unpin errors and failed deletions also appear as paused status. Removed image contents are not archived; a remotely available image can be downloaded again, but a local-only image may be unrecoverable. Use **Keep image** for such images.

## Scripted verification

```sh
bash scripts/test.sh
bash scripts/test-discovery-retention.sh --live-readonly
bash scripts/test-discovery-retention.sh --live-owned
```

The first command includes deterministic discovery, expiry, reuse, aliases, malformed data, race and persistence tests. Read-only mode verifies actual inventories without mutations. Owned mode loads a tiny unique empty OCI image, creates a **stopped** CLI-labelled container, verifies discovery and protection, removes that fixture container, advances an isolated test clock seven days and deletes only the fixture image. It does not wait seven days, run a VM, download a model, modify the host clock or age production images. Random fixture names and an exact command allowlist bound mutation scope; original container configurations and image references are compared afterward, and temporary files are removed.
