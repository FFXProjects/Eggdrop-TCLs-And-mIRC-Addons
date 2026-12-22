# FFX Channel TimeLimit v0.1.0-alpha

First public alpha of a lightweight help-channel session limiter.

## Highlights

- 20-minute initial visit, 10-minute post-voice grace and 20-minute ban.
- Voice cancellation and global/local +H helper exemptions.
- Rejoin-safe countdown, private notices and native temporary bans.
- Deferred expiry while deopped, with owner alerts and automatic recovery.
- No external database, dependencies or per-user timers.

## Validation

Live DALnet testing of dev.1a passed the main session, voice/devoice,
warning, ban/unban, rejoin, operator-loss/recovery and global-helper
exemption flows. The included 45 mocked Tcl assertions cover additional
edge cases. Not all IRCds have been tested.

## Deployment

Set the actual help channel, load the script, and explicitly enable
+ffxtimelimit on that channel. Remove obsolete time-limit scripts first.
Use one enforcing bot and review the README before enabling real bans.
Default timing values are intended for regular use, not the shortened
live-test timings. Existing configuration and native bans require review.

Original 2012 concept and script: jack3, with George (cr0ntab).
Modernized implementation: FireFoX / FFX Projects.
