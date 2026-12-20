# Changelog — FFX AKA System

## v0.1.0-alpha — 2026-12-20

- Promoted the live-tested dev.2 implementation without functional changes.
- Added public installation documentation, release notes, license and regression test materials.
- Retained alpha status pending live account-tracking verification, broader IRCd interoperability and extended-duration testing.

## v0.1.0-dev.2 — 2026-12-20

- Replaced the potentially unsafe Eggdrop 1.10.2 accounttracking call with independent checks for negotiated capabilities, WHOX support and WHOX configuration.
- Removed synchronous scanning from got-chanlist and from script initialization; periodic presence scanning and event-based observation remain.
- Revalidated DALnet stability, nickname associations, access control, channel isolation, automatic saving and restart persistence.
- Added mocked regression checks for missing and incomplete account tracking capabilities.

## v0.1.0-dev.1 — 2026-12-20

- Initial independent implementation.
- Opt-in monitoring and authorized private NOTICE queries.
- Account or exact user@host evidence, per-bot/network storage, presence-based retention and bounded record counts.
- One repeating periodic task, atomic dirty-only persistence, and defensive database loading.
- Superseded after a live Eggdrop segmentation fault during a channel synchronization callback.
