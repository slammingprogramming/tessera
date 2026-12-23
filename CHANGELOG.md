# Changelog

All notable changes are listed here, newest first. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project
uses [Semantic Versioning](https://semver.org/). Everything so far is verified only in the CraftOS-PC emulator, not in real Minecraft.

## [Unreleased]

### Added
- Contact, donation and security-reporting information: `docs/SUPPORT.md`, `SECURITY.md`, issue templates, a funding file, and the same details in the in-game manual (`thelp about`).
- Fuzz tests for the wire formats and protocol servers, a lab test that applies the installer use cases to a simulated network, and regression tests for the fixes below.

### Fixed
- MQTT: a will message now needs the right to publish, and a stored session can only be resumed by its own user.
- Mail: delivery to a list is per member (one full mailbox no longer blocks or repeats the others); mailbox and folder names are validated; MIME nesting and part counts are limited; line breaks can no longer inject headers; allow/deny lists are applied before SPF/DKIM/DMARC; DKIM checks at most two signatures per message; the failed-login table is bounded.
- Wi-Fi beacon decoding of short frames and the Modbus exception code for large function codes.
- Security review of the package manager, authentication, sandbox, network and file sharing:
  - Package names are validated everywhere they become file names or Lua source (registry fetch, offline bundles, lazy stubs); a hostile registry or bundle can no longer write an arbitrary `.json` file.
  - Install paths must be in canonical form, and no package may install the trust list, the user database, the package database or (except `core`) the boot file.
  - A registry index that was verified earlier is re-checked against the current trust list and expiry; a key revoked locally stays revoked after a signed trust update.
  - Encrypted `net` calls use a different keystream for the request and the reply (they used the same one).
  - Computer names in `net` are unique per paired computer, and `netfs` exports can be limited by computer id.
  - Sandboxed programs only receive network, device and http events when they were allowed those; the disk quota is counted per jail, not per open file.
  - Secrets (door keys, card ids, salts, DNS/NTP query ids, TCP sequence numbers, pairing keys) come from the new `tsr.entropy` module instead of `math.random`, and library code no longer reseeds the global generator.
  - A malformed version or range in a registry document is reported as a resolution error; a file download from a mounted share is capped at the announced size.

## [0.1.0] - not yet released

First public version: the core (boot, kernel, filesystem layer, recovery), the package manager with signed registries and offline bundles, the
installer and setup wizard with hardware detection and use cases, 93 optional packages (turtle jobs, redstone and device control, GUI, mobile and
TV interfaces, crypto, ssh, pgp, ntp, torrents, an in-game internet with switches, routers, firewalls, DNS, DHCP, Wi-Fi, BGP, web, TLS, mail with
anti-spam and anti-virus, MQTT, Modbus and a smart-home hub), and a manual. See [docs/ROADMAP.md](docs/ROADMAP.md) for what is built and what is planned.
