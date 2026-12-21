# FFX KeepOut v0.1.0-alpha

**Release date:** December 21, 2026

A lightweight opt-in Eggdrop utility for protecting +i and +k channels from unauthorized entry.

The tested dev.1 code is unchanged apart from its version label. Live verification on DALnet covered unauthorized and authorized JOINs, AutoInvite integration, ordinary-channel protection, timed ban expiration and keyed-channel removal. Sixteen mocked checks passed.

Kick-only is the default. If enabled, timed bans use native Eggdrop management. Grant authorized users the required flag before enabling protection and use one enforcing bot per channel. No custom timers, databases or external Tcl libraries.

Actual netsplit return behavior and wider IRCd compatibility remain unverified. See README.md for testing details and limitations.

Historical reference: keepout.tcl v1.3 by slennox. MIT license applies to the independent FFX implementation.
