# FFX YouTube v0.1.0-alpha

**Release date:** December 22, 2026

A compact, opt-in Eggdrop Tcl script for automatic YouTube title, uploader and duration announcements. No external API key, PHP backend, database or media downloads.

The alpha keeps the tested dev.2 lookup mechanism, adds the verified YouTube-style red-and-white prefix, and uses a portable default executable path. Live metadata tests on KIRE passed for watch and short links, including Greek text and timestamps. Local mocked checks passed for formatting, URL validation, concurrency, cooldown and failure cleanup.

Before enabling, configure a working yt-dlp executable and GNU timeout on the bot host. Remove old YouTube script source lines and restart to clear legacy binds. Enable with .chanset #channel +ytitle.

This is an alpha release: the availability of metadata depends on the external service and dependencies. See README.md for requirements and shared-hosting instructions.

Historical reference: YouTube Title 2.0.5 by BLaCkShaDoW. MIT license applies to the independent FFX implementation only.
