# Changelog

Notable changes to Tunnel to My Dash. Detailed user-facing notes for each
release are in [`docs/`](docs/).

## [1.1.2](docs/RELEASE_NOTES_1.1.2.md) - 2026-12-25

Maintenance and supply-chain update. There are no vault, profile or settings
changes.

### Added

- Automatic publishing of verified Linux, Windows and Android artifacts to
  GitHub Releases from `v*` tag builds, including per-platform checksum files,
  Android release certificate details and the matching release notes.

### Changed

- Updated Electron from 45.3.3 to 45.8.2 on desktop, bringing Chromium
  156.0.8078.159 and Node.js 24.24.0.
- Updated `golang.org/x/crypto` from 0.59.0 to 0.62.0 in the core, with
  `golang.org/x/net` 0.65.0 and `golang.org/x/sys` 0.51.0.
- Updated the test-only `github.com/coder/websocket` dependency from 1.8.15 to
  1.8.17.
- Updated desktop development dependencies: TypeScript 7.1.2 and
  `@types/node` 26.6.12.
- Updated CI actions: `actions/setup-node` 7.2.0 and `actions/setup-go` 7.1.0.

### Security

- Checkout steps no longer persist GitHub credentials in the workspace. Only
  the tag-only release publishing job receives `contents: write`.
- Documented the post-quantum position for the vault, browser TLS and
  WireGuard; no experimental post-quantum WireGuard handshake was enabled.

## [1.1.1](docs/RELEASE_NOTES_1.1.1.md) - 2026-11-19

Maintenance update on top of 1.1.0, with no new features or settings.

### Changed

- Updated Electron from 45.3.0 to 45.3.3 on desktop, including Node.js
  24.22.3.
- Updated `golang.org/x/crypto` from 0.58.0 to 0.59.0 in the core, with the
  matching `x/net` and `x/sys` updates.
- Updated CI actions: `actions/cache` 6.1.0 and `actions/setup-go` 7.0.0.

## [1.1.0](docs/RELEASE_NOTES_1.1.md) - 2026-11-17

Security-hardening release for the app-owned route to the home dashboard.

### Added

- HTTPS is required for external content by default, with a global opt-out
  for legacy HTTP widgets.
- Desktop dashboard sessions use a per-run authenticated loopback proxy.
- Privileged desktop IPC validates the sender window.
- Dedicated RSA 4096 Android release signing with v3 APK signing and CI
  verification.
- Bounded Argon2id KDF parameters and documented the Android loopback proxy
  limitation.

### Fixed

- Blocked loopback and link-local proxy bypasses in the desktop dashboard and
  Android WebView.
- Covered HTTP redirects and meta refresh in the desktop navigation policy.
- Cleared dashboard browser state on lock, close and quit on desktop and
  Android.
- Kept desktop proxy credentials out of renderer processes.

### Security

- Pinned CI actions, verified downloaded build tools and packaged app fuses,
  and switched desktop dependency installation to `npm ci`.

## 1.0 - 2026-11-14

Initial release.

- App-owned userspace WireGuard tunnel and localhost proxy for Linux, Windows
  and Android, without root or using the system VPN slot.
- Encrypted vault with Argon2id and XChaCha20-Poly1305, profiles, keyfile and
  password modes, and encrypted export/import.
- Electron desktop client with LAN-only defaults, external-content controls,
  saved dashboard logins and an auto-hiding toolbar.
- Native Android client with QR config import, foreground service, encrypted
  vault and system WebView dashboard.
- Linux AppImage, Windows portable `.exe` and Android APK packaging.
