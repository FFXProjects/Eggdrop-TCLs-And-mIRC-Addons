# Changelog — FFX YouTube

## v0.1.0-alpha — 2026-12-22

- First public alpha release of the tested yt-dlp-based implementation.
- Added a bold white-on-red [YouTube] prefix with a formatting reset.
- Retained title, uploader and duration retrieval with English reply labels.
- Retained per-channel activation, validated URLs, nonblocking lookup, single-request guard, cooldown and timeout.
- Kept the default executable portable and documented absolute paths and shared hosting.
- Live-tested on KIRE and passed local mocked Tcl regression checks.

## v0.1.0-dev.2

- Replaced the initial HTTP backend with local yt-dlp metadata lookup.
- Added GNU timeout, bounded output and nonblocking processing.
- Canonicalized video IDs and prevented playlist and media downloads.

## v0.1.0-dev.1

- Initial HTTP-based development prototype; superseded by dev.2.
