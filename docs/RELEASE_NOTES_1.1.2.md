# Tunnel to My Dash 1.1.2

A maintenance update on top of 1.1.1. There are no new features and no vault,
profile or settings changes.

## Updates

- Updated Electron from 45.3.3 to 45.8.2 on desktop, bringing Chromium
  156.0.8078.159 and Node.js 24.24.0 with the associated fixes.
- Updated `golang.org/x/crypto` from 0.59.0 to 0.62.0 in the core, with
  `x/net` 0.65.0 and `x/sys` 0.51.0.
- Updated the core test-only `github.com/coder/websocket` dependency from
  1.8.15 to 1.8.17.
- Updated desktop development dependencies: TypeScript 7.1.2 and
  `@types/node` 26.6.12.
- Updated CI actions: `actions/setup-node` 7.2.0 and `actions/setup-go` 7.1.0.

The 1.1.0 security work remains in place: the hardened browser boundary,
redirect policy, browser-state clearing, HTTPS default for external content,
bounded Argon2id parameters, desktop proxy authentication, IPC validation and
dedicated Android release signing.

## Release automation

Tag builds (`v*`) now verify the Linux, Windows and Android artifacts and
create or update the GitHub Release with the binaries, checksums, certificate
file and these release notes automatically.

## Post-quantum posture

The vault uses 256-bit symmetric XChaCha20-Poly1305. Modern Chromium can
negotiate hybrid post-quantum TLS key exchange for external HTTPS when the
server supports it. Standard WireGuard still uses a classical handshake; no
experimental post-quantum WireGuard protocol is enabled. Details are in
`docs/SECURITY.md`.

## Upgrading

- Desktop and Android 1.1.x: install over the previous version.
- Android 1.0: export the vault, uninstall 1.0, install 1.1.2 and import the
  vault. The signing key changed in 1.1.

Dashboard logins may still need to be entered again after lock or quit because
browser state is cleared.
