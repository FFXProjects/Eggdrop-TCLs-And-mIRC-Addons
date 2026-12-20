# FFX AutoInvite — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A lightweight Eggdrop Tcl utility that invites authorized users to a configured destination channel when they join an enabled source channel.

## Features

- One JOIN bind, no timers, no database.
- Independent opt-in activation per source channel.
- A configurable destination and one required local Eggdrop flag (default: uppercase I).
- Only invites recognized users with the required flag on the source channel.
- Requires the bot to be present and opped in the destination.
- Skips users already in the destination and the bot itself.
- Sends an INVITE and a private NOTICE using the normal server queue.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop IRC, server and channels modules.
- Source and destination channels configured in the bot, with the bot opped in the destination.
- Trusted Eggdrop user records and a configured channel file for native setting persistence.

## Installation

1. Copy the Tcl file to scripts/ in the Eggdrop working directory.
2. Edit the SETTINGS block. Replace the example #greeceops with your actual destination.

       variable destination "#YourOpsChannel"
       variable required_flag "I"

3. Remove any source lines for previous AutoInvite versions or equivalent legacy scripts. Add:

       source scripts/FFX-AutoInvite-v0.1.0-alpha.tcl

4. Rehash or restart Eggdrop. The load message shows the configured destination and required local flag.
5. On the partyline, enable the source channel and give a trusted user the local flag:

       .chanset #YourSourceChannel +ffxautoinvite
       .chattr YourHandle |+I #YourSourceChannel

   Replace the example names with actual bot channels and handles. Save settings using .chansave and .save where applicable.

## Usage

An authorized user joins an enabled source channel while not present in the destination. The bot queues an IRC INVITE and then a NOTICE:

    Invitation requested for #YourOpsChannel.

A NOTICE confirms that the request was queued, not that the IRC server accepted it. The user must still join the destination and satisfy applicable IRC network rules.

The user must have the configured **local** flag on the source channel. A global flag of the same letter does not grant access. Restrict permission to trustworthy user records and hostmasks.

## Disable

To stop invitations from a source channel:

    .chanset #YourSourceChannel -ffxautoinvite

To revoke an individual user's local permission:

    .chattr YourHandle |-I #YourSourceChannel

The activation flag is off by default on new configurations. The former legacy +invites setting is not used by FFX AutoInvite.

## Configuration and behavior

| Setting | Default | Description |
| --- | --- | --- |
| destination | #greeceops (example) | Single destination channel |
| required_flag | I | Single local Eggdrop flag |
| +ffxautoinvite | OFF | Per-source opt-in switch |

The script deliberately does not implement retry timers, cooldowns, networking probes or storage. Repeated qualifying JOINs while a user is outside the destination may generate repeated invitation requests; Eggdrop's ordinary server queue handles transmission. The destination operator requirement is deliberately conservative, even on networks that allow some non-operator invites.

## Test status

Live-tested on DALnet using Eggdrop 1.10.2. The qualifying JOIN, denied permission and already-in-destination behavior were verified. Eleven mocked Tcl regression checks passed, including disabled channels, unknown users, missing destination operator status and reload bind deduplication. Broader IRCd compatibility has not been live-verified; this remains an Alpha release.

## Credits and license

Historical reference: **Auto Invite Tcl 1.0 by BLaCkShaDoW (BLaCkShaDoW Productions).**

FFX AutoInvite is a fresh, independent implementation of that concept, developed and maintained by **George (aka FireFoX)** under FFX Projects. The MIT license applies to the new FFX implementation and documentation, not the historical script.

[FFX Projects](https://ffxprojects.site) | [IRCHistory.eu](https://irchistory.eu) | [GitHub](https://github.com/FFXProjects)
