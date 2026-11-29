#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# Disposable executable: always removed; no engine mutation in --live-readonly mode.
BIN="$(mktemp -t containerdesk-retention-test)"
trap 'rm -f "$BIN"' EXIT
xcrun swiftc -swift-version 5 -parse-as-library -target arm64-apple-macos26.0 \
 "$ROOT/Sources/Models.swift" "$ROOT/Sources/ResourceOperations.swift" "$ROOT/Sources/ProcessRunner.swift" \
 "$ROOT/Sources/RuntimeProjects.swift" "$ROOT/Sources/ImageRetention.swift" \
 "$ROOT/Tests/DiscoveryRetentionTests.swift" -o "$BIN"
"$BIN" "$@"
