# FFX GiveOP & TakeOP v2.0.0

![Version](https://img.shields.io/badge/Version-2.0.0-orange)
![Eggdrop](https://img.shields.io/badge/Eggdrop-1.10.x-blue)
![Tcl](https://img.shields.io/badge/Tcl-8.6%2B-blue)
![Permission](https://img.shields.io/badge/Required%20Flag-%2BM-orange)
![Status](https://img.shields.io/badge/Status-Live%20Tested-brightgreen)
![License](https://img.shields.io/badge/License-Pending-yellow)

Multi-channel IRC operator management in one Eggdrop Tcl script.

**Developer:** George (aka FireFoX)  
**Acknowledgments:** Desolator  
**Maintainer:** FFX Projects | IRCHistory.eu

> Preserving the past, building the future.

## Commands

| Command | Action | Default global flag |
|---|---|---|
| `!giveop nickname #channel1 #channel2 ...` | Queue `+o` | `+M` |
| `!takeop nickname #channel1 #channel2 ...` | Queue `-o` | `+M` |

Both commands are accepted only in the configured control channel (`#rmmbotlot` by default). A single file, `giveop.tcl`, provides both commands.

## Features

- Dynamic channel lists, without a hardcoded channel count.
- Shared global permission checks using Eggdrop custom flag M or N.
- Configurable control channel and separate command triggers.
- Private access denied NOTICE; silent outside the control channel.
- IRC case-mapped duplicate channel detection and configured channel spelling.
- Validation of channel configuration, bot presence, bot operator status and target presence.
- Skip users who already have the requested operator state.
- Optional absent-target notifications for GiveOP only.
- Native Eggdrop mode queue via `pushmode`.
- Color-coded replies, bold target names and channel names, and a result summary.
- Optional partyline audit logging.
- Rehash-safe bindings and migration of known previous GiveOP bindings.
- Input and configuration validation; no additional Tcl package dependencies.

## Requirements

- Eggdrop 1.10.x and Tcl 8.6+ (compatibility targets).
- Configured IRC channels and an authorized Eggdrop account.
- Bot present and opped in each target channel.

## Installation and Upgrade

1. Back up the existing script outside the scripts directory.
2. Replace `scripts/giveop.tcl` with the new file.
3. Review the integrated configuration section.
4. Ensure the following line is present exactly once in `eggdrop.conf`:

```tcl
source scripts/giveop.tcl
```

5. Rehash or restart Eggdrop. There is no separate `takeop.tcl` to load.
6. Ensure that no other script binds the same command triggers.

## Configuration

Edit only the section between START CONFIGURATION and END CONFIGURATION.

```tcl
variable settings [dict create \
    control_channel {#rmmbotlot} \
    trigger {!giveop} \
    take_trigger {!takeop} \
    permission M \
    notify_denied 1 \
    notify_target 1 \
    logging 1]
```

| Setting | Default | Description |
|---|---|---|
| control_channel | #rmmbotlot | Channel where both commands are accepted |
| trigger | !giveop | Grant operator command |
| take_trigger | !takeop | Remove operator command |
| permission | M | Global Eggdrop flag, uppercase M or N; shared by both commands |
| notify_denied | 1 | Private access denied NOTICE |
| notify_target | 1 | Notify absent target on GiveOP only |
| logging | 1 | Partyline activity logging |

Boolean settings accept 0 or 1. The two command triggers must be different.

## FFX Unified Permissions

The custom global Eggdrop flags `+M` and `+N` are independent. `+MN` grants both. Each script specifies which flag it requires. GiveOP and TakeOP share the same flag, `+M` by default.

```text
.chattr username +M
.chattr username -M
.chattr username
```

Use the Eggdrop account handle rather than the current IRC nickname. The script relies on Eggdrop account recognition and configured hostmask matching. Grant access only to trusted users.

## Usage Examples

In the configured control channel:

```text
!giveop George #IRC #Lobby #Help
!takeop George #IRC #Lobby #Help
!takeop George #chan1 #chan2 #chan3 #chan4 #chan5
```

Duplicate target channels are processed once. Normal IRC message-length and queue limits apply.

### Grant operator status

```text
[GiveOP] +o queued for George in #IRC.
[GiveOP] +o queued for George in #Lobby.
[GiveOP] Completed: 2 queued, 0 skipped.
```

### Remove operator status

```text
[TakeOP] -o queued for George in #IRC.
[TakeOP] George is not an operator in #Lobby.
[TakeOP] Completed: 1 queued, 1 skipped.
```

### Access denied

```text
[TakeOP] Access denied. You do not have permission to use this command.
```

The notice is private when enabled. No mode is queued. Commands outside the control channel are silently ignored.

### Other checks

Unconfigured channels, absent bot, missing bot operator status and absent target users are skipped. GiveOP skips already-opped users; TakeOP skips users who are not operators. When an absent target is encountered, only GiveOP may send the optional join reminder.

## IRC Color Standards

| Response | IRC color code |
|---|---|
| Success | 09 (light green) |
| Error / access denied | 04 (red) |
| Warning | 07 (orange) |
| Information | 10 (teal / cyan, client-dependent) |

Successful queued requests display the target nickname and channel in bold. Colors may vary by IRC client.

## Security and Limitations

- The bot must have operator status in each destination. Neither command bypasses server permissions or channel restrictions.
- Authorized users can request removal of operator status from any present opped nickname, including the bot itself. Grant permission with care.
- Queued mode requests do not confirm server application; automatic channel policies may later reverse a change.
- Target NOTICE delivery is not confirmed.
- Large requests may produce multiple IRC responses.
- Compatibility beyond the tested environments is not guaranteed.

## Testing

December 10, 2026: earlier GiveOP development versions were exercised on IRCHistory (Nemesis, Eggdrop/IRCu), including multi-channel processing, permission checks, duplicate handling, control-channel restriction, rehash and IRC colors. The preceding implementation was live-tested with up to three channels. Not every earlier test was independently repeated on the final color edition.

The development test report records 21 passing local Tcl mock checks for the combined GiveOP/TakeOP implementation, including five-channel give/take, mixed results, already-opped/not-opped handling, absent targets, duplicate detection, access denial, unknown accounts, control-channel restriction, unsafe input, color formatting, migration, rehash and configurable flags.

The operator confirmed successful live operation of `!takeop` on December 10, 2026, following the earlier successful GiveOP tests. The combined edition is therefore marked Live Tested for the reported basic functionality. Not all permission, rehash and edge-case tests were repeated on the combined edition. The reported mock tests do not establish actual server mode changes or complete runtime compatibility.

## Documentation and Credits

- [Changelog](CHANGELOG.md)
- [Credits](CREDITS.md)
- [Licensing status](LICENSE)

Developer: George (aka FireFoX). Acknowledgments: Desolator.

## Official Websites

- Project: https://irchistory.eu
- Developer: https://ffxprojects.site
- GitHub: https://github.com/FFXProjects/Eggdrop-TCLs

## License

Pending — not cleared for public distribution. This package is for local development and testing only; no public distribution license is granted.

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Preserving the past, building the future.*

*Where it all begun... IRC is still here.*
