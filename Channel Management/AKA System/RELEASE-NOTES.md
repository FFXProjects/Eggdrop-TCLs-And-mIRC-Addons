# FFX AKA System v0.1.0-alpha

**Release date:** December 20, 2026

First public alpha of the lightweight, independent FFX nickname-history system for Eggdrop.

## Highlights

- One exact-nickname command: !aka nickname.
- Independent per-channel monitoring and query flags.
- Private NOTICE results, global +M authorization, and clear evidence labels.
- Account matching where supported; exact user@host fallback.
- Sixty-day retention based on observed presence.
- A single five-minute periodic timer and a private native Tcl database.

## Verification

The dev.2 implementation passed live functional testing on DALnet using Eggdrop 1.10.2 and Tcl 8.6.16. The alpha changes only the version label. Mocked Tcl regression tests also cover the account path, database isolation, expiration and failure handling.

Live account matching and IRCu compatibility are not yet verified for AKA. This is an opt-in alpha, not a universal compatibility or identity guarantee.

## Installation

Read README.md, configure your access and channel flags, and follow the privacy and storage guidance. Remove previous AKA source lines before loading the alpha. Use a protected data directory and do not publish its contents.

**License:** MIT
