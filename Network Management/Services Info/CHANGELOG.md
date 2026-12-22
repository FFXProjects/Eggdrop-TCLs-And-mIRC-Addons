# Changelog

## v0.1.0-alpha — 2026-12-23

First public alpha, based on the verified dev.2d implementation.

- Automatic GNUWorld/CService and NickServ/ChanServ detection.
- VERSION discovery with exact-server fallback and owner notifications on
  unsupported or inconclusive detection.
- INFO/CHANINFO routing with DALnet full service addressing.
- Private English-language results with verified sender/recipient checks.
- Recognized public fields, INVISIBLE/LANG and non-expiring nickname messages.
- Differentiated username, nickname and channel not-found responses.
- One outstanding request, bounded collection, cooldown and timeout.
- 94 mocked Tcl assertions passing; core workflows live-tested on
  IRCHistory and DALnet.

Additional visible GNUWorld account fields and broader service-specific
reply formats remain planned for future versions.
