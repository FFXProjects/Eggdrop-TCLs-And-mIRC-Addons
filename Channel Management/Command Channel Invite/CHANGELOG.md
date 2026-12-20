# Changelog — FFX AutoInvite

## v0.1.0-alpha — 2026-12-20

- Promoted the live-tested dev.1 implementation without functional changes.
- Added documentation, release notes, license and regression test materials.
- Retained Alpha status pending broader network testing.

## v0.1.0-dev.1 — 2026-12-20

- Fresh, lightweight implementation inspired by the historical Auto Invite Tcl concept.
- Independent per-channel opt-in flag and configurable destination/local access flag.
- Uses the native JOIN event handle and protects against unnecessary invitations to existing destination members.
- Requires the bot to be present and opped in the destination.
- Regular server queue, no timers or database.
- Verified on DALnet and through mocked Tcl regression tests.
