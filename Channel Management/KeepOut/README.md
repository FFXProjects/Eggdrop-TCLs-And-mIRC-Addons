# FFX KeepOut — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A simple, opt-in Eggdrop Tcl utility that protects invite-only (+i) and keyed (+k) IRC channels from unauthorized JOINs and returns from netsplits.

## Features

- Independent activation per channel; disabled by default.
- Protection applies only to channels with +i and/or +k.
- Global OR local custom +I authorization by default.
- Kick-only default; optional timed channel ban managed by Eggdrop.
- Native JOIN and REJN event bindings.
- No custom timers, separate databases or external Tcl libraries.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop server, IRC and channels modules.
- A configured channel and an opped bot in that channel.
- Use only on channels you administer, with one enforcing bot per channel.

## Installation

1. Copy the Tcl file to scripts/ in the working directory.
2. Remove source lines for previous or competing KeepOut implementations. Add:

       source scripts/FFX-KeepOut-v0.1.0-alpha.tcl

3. Rehash or restart Eggdrop.
4. Grant authorized handles the required flag **before** enabling protection. For example:

       .chattr YourHandle |+I #RestrictedChannel
       .chanset #RestrictedChannel +ffxkeepout

   A global +I flag also permits entry. Administrators, including owners, are not implicitly exempt from the configured access check.
5. Save user and channel settings with the native Eggdrop persistence commands.

To disable protection:

    .chanset #RestrictedChannel -ffxkeepout

Disabling the flag stops new KeepOut actions; it does not remove existing bans.

## Settings

Edit the SETTINGS block at the beginning of the Tcl:

| Setting | Default | Description |
| --- | --- | --- |
| allowed_flag | I | Single Eggdrop flag, global OR local to the protected channel |
| ban_minutes | 0 | 0 = kick only; positive number = timed channel ban in minutes |
| ban_type | 0 | Native Eggdrop maskhost type, 0 through 9 |
| reason | Restricted channel. Access denied. | Kick and ban reason |
| logging | 1 | 1 = action logs, 0 = disabled |

By default, the ban type is *!user@host. Type 2 uses *!*@host and can affect more users sharing the same host; choose mask types carefully. A positive duration creates a sticky native channel ban that expires through Eggdrop. The script does not add permanent bans and does not replace existing matching ban entries.

## Behavior

On a JOIN or REJN event, KeepOut checks channel activation, bot presence and operator status, and actual +i/+k modes. Authorized users and the bot itself are not removed. Unknown or unauthorized users are kicked on qualifying events. Only the event-triggered user is checked; enabling the flag does not scan or purge existing members.

If using FFX AutoInvite, remember that local +I on the source channel is independent of local +I on the destination. An authorized invitee must also hold the required access on the destination (or have the global flag).

Regular Eggdrop queues and native ban management are used. The script intentionally does not implement its own flood limiter or scheduler. Avoid enabling multiple enforcing bots, and use caution when many users return from a netsplit.

## Test status

Live functional testing on DALnet using Eggdrop 1.10.2 confirmed:

- Unauthorized JOIN removal in an invite-only channel.
- Authorized entry and integration with FFX AutoInvite.
- No KeepOut action in an ordinary channel without +i/+k.
- A timed native ban, sticky status and automatic removal on expiration.
- Unauthorized JOIN removal in a keyed channel.

During the keyed-channel trial an additional host-only ban appeared, although the KeepOut settings subsequently showed kick-only mode and ban type 0. Its source was not established. The KeepOut kick was confirmed; other moderation scripts/settings should be considered when investigating additional channel mode changes.

Sixteen mocked Tcl regression checks passed, including disabled-channel behavior, missing operator status, existing-ban preservation, invalid host handling and JOIN/REJN binding reload. Actual netsplit return behavior and other IRCds have not been live-verified.

## Credits and license

Historical reference: **keepout.tcl v1.3 (27 May 2000), by slennox**.

FFX KeepOut is a fresh, independent implementation of the historical restricted-channel protection concept, maintained by George (aka FireFoX).

The MIT license applies to the new FFX implementation and documentation, not the historical script.

[FFX Projects](https://ffxprojects.site) | [IRCHistory.eu](https://irchistory.eu) | [GitHub](https://github.com/FFXProjects)
