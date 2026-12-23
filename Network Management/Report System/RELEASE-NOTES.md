# FFX Report System v0.1.0-alpha

First public alpha of a lightweight centralized report and acknowledgement
system for Eggdrop.

Configure the help and staff channels, enable +chanreport on reportable
channels, and grant authorized staff local +o in the staff channel.

The default limit is three reports per target within a rolling ten-minute
window. Reports remain pending for one hour. The staff acknowledgement
does not reset the rate limit. Self-report attempts trigger a two-minute
mute for non-channel reports only.

Core workflows verified live on DALnet. All 54 mocked regression checks
passed. Broader compatibility and long-running deployment remain to be
verified. Version label only changed from dev.1b.

Historical origin: IrCQNet ChanOps Report System. Original author unknown
(possibly rmm); 2012 revision by George (FireFoX). Independent modern
implementation by FFX Projects, 2026, released under MIT.

See README.md for configuration, workflow and privacy limitations.
