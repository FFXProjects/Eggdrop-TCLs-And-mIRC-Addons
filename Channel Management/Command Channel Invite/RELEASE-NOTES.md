# FFX AutoInvite v0.1.0-alpha

**Release date:** December 20, 2026

A simple, opt-in Eggdrop JOIN utility for inviting authorized users to a configured destination. One JOIN bind, no database and no timers.

The tested dev.1 implementation is unchanged apart from its version label. Live verification on DALnet covered authorized invitations, missing local permissions and suppression of invitations to current destination members. Eleven mocked checks passed.

Configure the destination before loading; activation is per source channel using +ffxautoinvite. The required flag is a local Eggdrop flag, I by default. See README.md.

Historical reference: Auto Invite Tcl 1.0 by BLaCkShaDoW. MIT license applies to the independent FFX implementation only.
