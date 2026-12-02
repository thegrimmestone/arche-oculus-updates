#!/bin/bash
# Publish a new OTA web bundle for Arche Oculus.
# Usage:  ./publish.sh <version> [notes]
#   version: the new web version, e.g. 1.0.1 (must be higher than the last).
#   notes:   optional one-line note for the manifest.
# What it does:
#   1. Builds the web app (npm run build -> dist/).
#   2. Zips dist/ into bundles/<version>.zip (index.html at the zip root).
#   3. Computes the SHA-256 checksum of the zip.
#   4. Rewrites latest.json to point at the new bundle.
# Then commit + push this repo; GitHub Pages serves the new manifest and
# every installed copy of the app picks the update up on its next launch.
# Native-shell changes (new plugin, permission, version bump) still need
# a new APK — only web content (HTML/CSS/JS) can go out this way.
set -e
cd "$(dirname "$0")/.."
VERSION="${1:?usage: ./publish.sh <version> [notes]}"
NOTES="${2:-}"
npm run build >/dev/null 2>&1 || npm run build
BUNDLE="updates/bundles/${VERSION}.zip"
mkdir -p updates/bundles
rm -f "$BUNDLE"
(cd dist && zip -qr "../$BUNDLE" .)
CHECKSUM=$(sha256sum "$BUNDLE" | awk '{print $1}')
cat > updates/latest.json << JSONEOF
{
  "bundleId": "${VERSION}",
  "version": "${VERSION}",
  "url": "https://thegrimmestone.github.io/arche-oculus-updates/bundles/${VERSION}.zip",
  "checksum": "${CHECKSUM}",
  "minAppVersion": "1.0",
  "notes": "${NOTES}"
}
JSONEOF
echo "Published web ${VERSION}"
echo "  bundle:   $BUNDLE ($(du -h "$BUNDLE" | cut -f1))"
echo "  sha256:   $CHECKSUM"
echo "  manifest: updates/latest.json"
echo "Next: commit + push this repo; GitHub Pages serves it."
