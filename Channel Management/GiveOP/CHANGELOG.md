# Changelog

All notable changes to FFX GiveOP & TakeOP will be documented here.

## [Unreleased]

### Planned

- Additional live regression testing of the combined GiveOP and TakeOP implementation.
- Further network compatibility testing.
- Resolve licensing before public distribution.

## [2.0.0] - 2026-12-10 (development)

### Added

- `!takeop` for multi-channel removal of operator status (`-o`).
- Separate configurable TakeOP command trigger.
- Shared processing and permission checks for both commands, requiring global `+M` by default (or configured `+N`).
- TakeOP handling for users who are not operators, with a warning and skipped count.
- Command-specific `[GiveOP]` and `[TakeOP]` labels and usage messages.
- Validation preventing identical command triggers.
- Rehash-safe installation of both command bindings and migration from the preceding GiveOP binding.

### Retained

- Dynamic target-channel processing with no hardcoded three-channel limit.
- Configurable control channel (`#rmmbotlot` by default).
- Dictionary-based integrated configuration.
- IRC case-mapped duplicate detection and channel spelling resolution.
- Checks for bot presence, operator status, target presence and configured channels.
- Private access denied notices and optional audit logging.
- Native Eggdrop mode queue and summary of queued/skipped destinations.
- IRC color-coded responses and bold formatting.
- Optional absent-target join reminder for GiveOP; not sent by TakeOP.
- FFX Projects and IRCHistory.eu branding and Desolator acknowledgment.

### Validation

Earlier GiveOP development versions were live-tested on IRCHistory using Nemesis. Tests included requests across up to three channels, permission checks, duplicates, channel restrictions, rehash and colors.

The development test report records 21 passing Tcl mock checks for the combined implementation, including five-channel grant/removal, permission rejection, mixed results, input validation, trigger conflict detection, formatting, migration and repeated loading.

The operator confirmed successful live operation of TakeOP on December 10, 2026, following successful GiveOP testing. Basic functionality is marked Live Tested. Not all earlier security and rehash tests were repeated on the combined edition. Queued modes are requests, not confirmation of server application. The same unreleased version number is retained.

### Licensing

Public distribution clearance is pending.

---

Developer: George (aka FireFoX)

Acknowledgments: Desolator

Maintainer: FFX Projects

Project: https://irchistory.eu

Development: https://ffxprojects.site
