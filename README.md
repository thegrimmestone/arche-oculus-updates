# Arche Oculus — OTA update hosting

This folder is the **GitHub Pages site** for Arche Oculus over-the-air (OTA)
web updates. It is published as the repo `arche-oculus-updates`, served at:

- Manifest: `https://thegrimmestone.github.io/arche-oculus-updates/latest.json`
- Bundles: `https://thegrimmestone.github.io/arche-oculus-updates/bundles/<version>.zip`

## How it works

- The app checks `latest.json` on launch. If `bundleId` is newer than the
  web version it is running, it downloads the zip, verifies the SHA-256
  `checksum` (the plugin rejects a bundle whose checksum does not match),
  sets it as the next bundle, and reloads onto it.
- A friend's copy of the same APK gets the same updates automatically —
  the check is built into the app, not tied to any account or Nexon tag.
- Only web content (HTML/CSS/JS) comes over the air. Native-shell changes
  (a new Capacitor plugin, a permission change, a version bump) still need
  a new APK.

## Publishing a new web version

From the project root (`arche-oculus/`):

```bash
./updates/publish.sh 1.0.1 "Short note about this update"
```

That builds the web app, zips `dist/` into `updates/bundles/1.0.1.zip`,
computes its SHA-256, and rewrites `updates/latest.json`. Then commit and
push this repo — GitHub Pages serves the new manifest and every installed
copy picks it up on its next launch.

## Setting up GitHub Pages (one time)

1. Create a **public** GitHub repo named `arche-oculus-updates` and push
   this folder's contents to it.
2. In the repo: Settings → Pages → Build and deployment → Source:
   **Deploy from a branch**, Branch: `main`, Folder: `/ (root)`.
3. Confirm `https://thegrimmestone.github.io/arche-oculus-updates/latest.json`
   loads in a browser. (If the GitHub username differs, update the URL in
   `src/ota.js` (`OTA_MANIFEST_URL`) and in `updates/publish.sh`, rebuild,
   and republish the APK.)

## Files

- `latest.json` — the manifest the app reads on launch.
- `bundles/` — one zip per published web version.
- `publish.sh` — build + zip + checksum + manifest updater.
