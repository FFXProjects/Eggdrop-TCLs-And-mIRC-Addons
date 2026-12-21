# Changelog — FFX KeepOut

## v0.1.0-alpha — 2026-12-21

- Promoted the live-tested dev.1 implementation without functional changes.
- Added documentation, release notes, license and regression test materials.
- Retained Alpha status pending broader live testing.

## v0.1.0-dev.1 — 2026-12-21

- Independent, lightweight implementation of restricted-channel protection.
- Opt-in channel flag and configurable global/local access flag.
- JOIN and REJN event handling with channel mode and bot operator checks.
- Kick-only default, optional timed channel bans through native Eggdrop.
- No separate database, custom timers or external Tcl libraries.
- Verified on DALnet through live functional and mocked Tcl testing.
