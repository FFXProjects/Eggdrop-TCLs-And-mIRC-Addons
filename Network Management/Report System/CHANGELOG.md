# Changelog

## v0.1.0-alpha — 2026-12-23

First public alpha, based on the verified dev.1b implementation.

- Centralized help-to-staff channel reporting.
- Per-target +chanreport flag.
- Rolling limit of three reports per target per ten minutes.
- Staff acknowledgement restricted to local Eggdrop +o.
- One public acknowledgement and deduplicated private NOTICEs.
- Sixty-minute pending report lifetime.
- Self-report response with a 120-second non-channel command mute.
- Independently validated user input and IRC-safe output.
- 54 mocked Tcl assertions passing; core workflows live-tested on DALnet.

No database or automatic bans.
