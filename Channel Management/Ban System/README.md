# FFX Ban System

![FFX Projects](https://img.shields.io/badge/FFX-Projects-orange)
![IRCHistory](https://img.shields.io/badge/IRC-History-cyan)
![TCL Version](https://img.shields.io/badge/TCL-v2.0.0-blue)
![mIRC Addon](https://img.shields.io/badge/mIRC-v1.0.0-blue)
![Eggdrop](https://img.shields.io/badge/Eggdrop-1.10.x-green)
![Status](https://img.shields.io/badge/Status-Live_Tested-brightgreen)
![Permission](https://img.shields.io/badge/Global_Flag-%2BM-orange)
![Commands](https://img.shields.io/badge/Commands-19-blue)

### Preserving the past, building the future.

A unified Global and Channel Ban Management System for Eggdrop IRC bots, accompanied by a native mIRC administration addon.

Modern revision by **George (aka FireFoX) — FFX Projects**.

Part of the **IRCHistory.eu** initiative.

---

## Overview

FFX Ban System combines Global Ban and Channel Ban management into a single Tcl script with a shared configuration, permission system and WHOIS engine.

The companion mIRC addon provides a native graphical administration interface, allowing authorized users to manage bans without memorizing IRC commands.

Global bans apply to channels managed by the Eggdrop bot. They are not IRC network-wide G-Lines or K-Lines.

---

## Components

| Component | Version | Description |
|---|---|---|
| [bansystem.tcl](bansystem.tcl) | 2.0.0 | Unified Eggdrop Ban Management System |
| [FFX Ban System-mIRC Addon.mrc](FFX%20Ban%20System-mIRC%20Addon.mrc) | 1.0.0 | Native mIRC Ban Management Addon |

---

## Project Revival

Originally developed in the early 2000s, the scripts were maintained and enhanced by successive contributors.

Rediscovered, revived and modernized in 2026 by George (aka FireFoX) under FFX Projects.

The modern revision unifies the legacy ban tools, improves their architecture and functionality, and introduces a companion mIRC addon.

See [CREDITS.md](CREDITS.md) for attribution.

---

## Features

### Global Ban Management

- Temporary and permanent host bans.
- Temporary and permanent nickname bans.
- Exact-mask ban removal.
- Global banlist pagination and search.
- Detailed ban information.
- Automatic expiration through Eggdrop.

### Channel Ban Management

- Channel-specific host and nickname bans.
- Temporary and permanent bans.
- Channel banlist pagination and search.
- Detailed ban information.
- Manual IRC channel ban removal.
- Managed channel and bot operator status validation.

### Shared Core

- Unified configuration and global Eggdrop permission flag.
- Shared asynchronous WHOIS engine with timeout and quarantine management.
- IRC nickname case mapping and hostmask validation.
- Duplicate ban prevention and exact-mask Global/Channel conflict protection.
- Bot, staff, control channel member and broad-mask protection.
- Telnet hostmask exception handling.
- IRC color-coded responses and private access denied notifications.
- Partyline activity logging and automatic saving of banlist changes.
- Native Eggdrop ban enforcement.

---

## Requirements

### Eggdrop

- Eggdrop 1.10.x.
- Tcl 8.6 or newer.
- Configured IRC channels and appropriate channel operator permissions.
- Authorized Eggdrop accounts with the required global custom flag (+M by default).

### mIRC Addon

- mIRC for Windows with native dialog and Remote Script support.
- Connection to the configured IRC server.
- Access to the configured control channel.
- FFX Ban System v2.0.0 installed on Eggdrop.

---

## Downloads

| Component | Version | File |
|---|---|---|
| FFX Ban System — Eggdrop Tcl | 2.0.0 | [bansystem.tcl](bansystem.tcl) |
| FFX mIRC Ban System | 1.0.0 | [FFX Ban System-mIRC Addon.mrc](FFX%20Ban%20System-mIRC%20Addon.mrc) |

Both components have been exercised together on the IRCHistory IRC network.

The Tcl implementation is the core component. The companion mIRC addon is optional.

Source availability is not a grant of redistribution or modification rights. Historical Tcl distribution clearance remains pending.

Obtain an authorized copy before deployment; see [LICENSE](LICENSE).

---

## Installation — Eggdrop

1. Obtain an authorized copy of `bansystem.tcl`.
2. Place the file in your Eggdrop scripts directory.
3. Review the integrated configuration.
4. Back up your existing configuration and banlists.
5. Disable earlier GlobalBan, ChannelBan and ChannelUnban scripts.
6. Disable incompatible legacy WHOIS scripts.
7. Add the following line to `eggdrop.conf`:

```tcl
source scripts/bansystem.tcl
```

8. Assign the required global permission to authorized users.
9. Restart Eggdrop.

A full restart is recommended when replacing legacy scripts to ensure that obsolete bindings are removed.

Do not load the standalone GlobalBan script together with FFX Ban System.

---

## Configuration

The configuration is located directly inside `bansystem.tcl`.

| Setting | Default | Description |
|---|---|---|
| control_channel | #rmmbotlot | Administrative command channel |
| permission | M | Required global Eggdrop flag |
| enable_global_bans | 1 | Enable Global Ban management |
| enable_channel_bans | 1 | Enable Channel Ban management |
| default_duration | 1440 | Global Ban duration in minutes |
| channel_default_duration | 240 | Channel Ban duration in minutes |
| max_duration | 43200 | Maximum temporary duration in minutes |
| whois_timeout | 15 | WHOIS timeout in seconds |
| protect_bot | 1 | Enable bot protection |
| protect_staff | 1 | Enable staff protection |
| protect_control_members | 1 | Protect control channel members |
| protect_broad_masks | 1 | Reject excessively broad masks |
| protected_masks | Empty | Additional protected hostmasks |
| notify_denied | 1 | Private access denied notifications |
| logging | 1 | Enable partyline logging |
| save_changes | 1 | Save changes automatically |
| sticky_bans | 0 | Enable sticky bans |
| list_page_size | 8 | Banlist entries per page |

Review the configuration in the installed source file before deployment.

Adjust the control channel and protection settings to match your own network.

---

## Permission Management

All administrative commands require the global Eggdrop custom flag +M by default.

Example from the Eggdrop partyline:

```text
.chattr Username +M
```

To remove the permission:

```text
.chattr Username -M
```

| Permission | Access |
|---|---|
| Global +M | Allowed |
| Global +MN | Allowed |
| Global +N only | Denied |
| Channel-specific +M only | Denied |
| Unknown Eggdrop account | Denied |

The custom flags M and N are independent.

Commands issued outside the configured control channel are ignored.

Unauthorized access is reported through a private NOTICE:

```text
[BanSystem] Access denied. You do not have permission to use this command.
```

Permissions are managed through native Eggdrop user accounts.

No external account database is required.

---

## Available Commands

### Global Ban Commands

| Command | Description |
|---|---|
| `!agban` | Temporary global host ban |
| `!pgban` | Permanent global host ban |
| `!anban` | Temporary global nickname ban |
| `!pnban` | Permanent global nickname ban |
| `!aguban` | Remove a global ban |
| `!gbanlist` | Display global banlist |
| `!gbansearch` | Search global banlist |
| `!banreason` | Display global ban information |
| `!gbanhelp` | Global Ban command help |

### Channel Ban Commands

| Command | Description |
|---|---|
| `!acban` | Temporary channel host ban |
| `!pcban` | Permanent channel host ban |
| `!cnban` | Temporary channel nickname ban |
| `!pcnban` | Permanent channel nickname ban |
| `!acuban` | Remove a channel ban |
| `!cbanlist` | Display channel banlist |
| `!cbansearch` | Search channel banlist |
| `!cbanreason` | Display channel ban information |
| `!cbanhelp` | Channel Ban command help |

### General Commands

| Command | Description |
|---|---|
| `!banhelp` | Display Global and Channel Ban commands |

**Total available commands: 19.**

---

## Command Syntax

### Global Ban Syntax

```text
!agban target ?duration? reason
!pgban target reason
!anban nick ?duration? reason
!pnban nick reason
!aguban exact-mask
!banreason exact-mask
!gbanlist ?page?
!gbansearch pattern ?page?
!gbanhelp
```

### Channel Ban Syntax

```text
!acban #channel target ?duration? reason
!pcban #channel target reason
!cnban #channel nick ?duration? reason
!pcnban #channel nick reason
!acuban #channel exact-mask
!cbanreason #channel exact-mask
!cbanlist #channel ?page?
!cbansearch #channel pattern ?page?
!cbanhelp
```

### Combined Help

```text
!banhelp
```

Arguments enclosed in question marks are optional.

---

## Command Examples

### Temporary Global Bans

```text
!agban Testnick Flooding
!agban Testnick 30m Flooding
!agban *!*@example.net 6h Spamming
!anban Testnick 2h Repeated abuse
```

### Permanent Global Bans

```text
!pgban Testnick Repeated abuse
!pnban Testnick Persistent flooding
```

### Global Banlist Management

```text
!gbanlist
!gbanlist 2
!gbansearch *example.net*
!banreason *!*@example.net
!aguban *!*@example.net
```

### Temporary Channel Bans

```text
!acban #IRC Testnick Flooding
!acban #IRC Testnick 30m Flooding
!acban #IRC *!*@example.net 6h Spamming
!cnban #IRC Testnick 2h Repeated abuse
```

### Permanent Channel Bans

```text
!pcban #IRC Testnick Repeated abuse
!pcnban #IRC Testnick Persistent flooding
```

### Channel Banlist Management

```text
!cbanlist #IRC
!cbanlist #IRC 2
!cbansearch #IRC *example.net*
!cbanreason #IRC Testnick!*@*
!acuban #IRC Testnick!*@*
```

### Explicit Hostname Interpretation

Use `host:` to force hostname interpretation when required:

```text
!agban host:example.net 30m Spamming
```

---

## Ban Duration

| Format | Duration |
|---|---|
| 15m | 15 minutes |
| 30m | 30 minutes |
| 1h | 1 hour |
| 6h | 6 hours |
| 12h | 12 hours |
| 1d | 1 day |
| 7d | 7 days |
| 30d | 30 days |

- **Default Global Ban duration:** 24 hours.
- **Default Channel Ban duration:** 4 hours.
- **Maximum temporary ban duration:** 30 days by default.

Permanent bans are created through their dedicated permanent ban commands.

A reason is required when creating a ban.

### Temporary Ban Information

```text
[BanSystem] *!*@example.net | Remaining: 9 minutes 49 seconds | By: FireFoX | Reason: Testing global ban
```

### Permanent Ban Information

```text
Duration: Permanent
```

---

## Global and Channel Ban Conflict Protection

The same exact hostmask cannot be added simultaneously to the Global Banlist and a Channel Banlist through FFX Ban System.

This prevents conflicting native Eggdrop ban removal and expiration behavior.

Existing conflicting entries require administrative resolution before removal through the script.

Protection concerns identical masks and does not guarantee detection of all overlapping wildcard bans.

---

## Manual Channel Ban Removal

The `!acuban` command can remove an exact traditional hostmask observed in the IRC channel banlist, even when it is not stored internally by Eggdrop.

The bot must be present in the channel with operator status.

The requested mask must not be required by an identical Global Banlist entry.

```text
!acuban #IRC *!*@example.net
```

A queued mode change does not constitute confirmation that the IRC server has applied it.

Channel banlist commands display internally stored channel bans, not global bans or manually applied modes.

---

## FFX mIRC Ban System v1.0.0

![Version](https://img.shields.io/badge/Version-1.0.0-blue)
![Platform](https://img.shields.io/badge/Platform-mIRC-orange)
![Interface](https://img.shields.io/badge/Interface-Native_Dialog-green)
![Status](https://img.shields.io/badge/Status-Basic_Live_Tested-brightgreen)

The companion addon provides a unified native mIRC dialog for managing Global and Channel Bans.

Developed by **George (aka FireFoX)** under FFX Projects.

The addon communicates with the FFX Ban System through the configured control channel.

It does not replace the Tcl implementation or bypass Eggdrop permission validation.

### Addon File

[View or download the mIRC addon](FFX%20Ban%20System-mIRC%20Addon.mrc)

### Installation

1. Obtain an authorized copy of `FFX Ban System-mIRC Addon.mrc`.
2. Place it in your mIRC scripts directory.
3. Unload any previous version of the addon.
4. Load the new version:

```mirc
/load -rs "FFX Ban System-mIRC Addon.mrc"
```

5. Connect to the intended IRC network.
6. Configure the connection:

```mirc
/ffxadminsetup
```

7. Join the configured control channel.

The addon starts in Preview Mode.

---

## mIRC Nicklist Menu

Right-click a nickname in a channel nicklist and select **FFX Ban System**.

The selected nickname is automatically transferred to the administration dialog.

### Dialog Fields

- Selected Nick
- #Channel (Optional)
- Reason
- Duration
- Hostmask (For UnBan)

### Dialog Buttons

- Global Ban / Channel Ban
- Nickname Ban
- Remove Ban
- Show Banlist
- Live ON / OFF
- Close

---

## Screenshots & User Interface

### Global and Channel Ban Management

| Global Ban Mode | Channel Ban Mode |
|:---:|:---:|
| ![Global Ban Dialog](screenshots/global-ban-dialog.png) | ![Channel Ban Dialog](screenshots/channel-ban-dialog.png) |

The administration interface automatically switches between Global and Channel scope depending on the optional Channel field.

### Integrated Context Menus

| Nicklist Menu | Channel Menu |
|:---:|:---:|
| <img src="screenshots/nicklist-menu.png" width="300" alt="Nicklist menu illustration"> | <img src="screenshots/channel-menu.png" width="300" alt="Channel menu illustration"> |

The addon integrates into native mIRC context menus, providing quick access to the administration dialog and Global Banlist.

### Ban Duration Options

<p align="center">
  <img src="screenshots/duration-options.png" width="500" alt="Ban duration options">
</p>

The duration selector provides predefined temporary durations, permanent bans, custom duration support and scope-dependent defaults (24 hours global / 4 hours channel).

### Screenshot Information

The dialog screenshots were captured from the actual mIRC addon running in Windows.

The context menu illustrations were simplified using AI-assisted image editing and are not unmodified screenshots.

FFX mIRC Ban System v1.0.0 — December 2026.

---

## Global and Channel Scope

| Action | Global Scope | Channel Scope |
|---|---|---|
| Temporary Host Ban | `!agban` | `!acban` |
| Permanent Host Ban | `!pgban` | `!pcban` |
| Temporary Nickname Ban | `!anban` | `!cnban` |
| Permanent Nickname Ban | `!pnban` | `!pcnban` |
| Remove Ban | `!aguban` | `!acuban` |
| Show Banlist | `!gbanlist` | `!cbanlist` |

An empty Channel field selects Global scope.

A populated Channel field selects Channel scope.

An invalid channel does not fall back to Global scope.

The default duration option uses 24 hours for Global Bans or 4 hours for Channel Bans.

---

## mIRC Channel Menu

Right-click inside any eligible channel on the configured IRC connection:

```text
Show Banlist (#rmmbotlot)
Show Ban System Dialog
```

The first option requests the Global Banlist.

The second opens the administration dialog without sending a command.

The displayed control channel name follows the configured profile.

When the dialog is opened without a selected nickname, ban creation is disabled while banlist and unban functionality remain available.

---

## Live and Preview Mode

### Preview Mode

- Displays the generated command locally.
- Does not transmit administrative commands.
- Suitable for configuration and testing.

### Live Mode

- Sends commands directly to the configured control channel.
- Does not display individual action confirmation dialogs.
- Requires explicit activation.

Use the Live ON / OFF button to switch between modes, or use:

```mirc
/ffxbanlive
/ffxbanpreview
```

The addon does not bypass Eggdrop permission checks.

Live Mode should only be used by authorized administrators.

Always verify the selected nickname, channel scope and duration before executing an action.

---

## IRC Color Standards

| Response | IRC Color Code |
|---|---|
| Success | 09 |
| Error | 04 |
| Warning | 07 |
| Information | 10 |

Server-side command responses use the `[BanSystem]` prefix.

Technical enforcement information is recorded in the Eggdrop partyline.

Actual colors may vary by IRC client.

---

## Testing and Validation

### Eggdrop Tcl Mock Testing

| Result | Count |
|---|---|
| Passed | 106 |
| Failed | 0 |

The standalone Tcl mock suite was rerun successfully after the 2026 attribution-only header update.

The functional Tcl body was verified byte-for-byte unchanged.

These tests use mocked Eggdrop APIs, not a real IRC server.

Coverage includes:

- Global and Channel Ban regression.
- Temporary and permanent bans.
- Global and Channel conflict protection.
- Permission validation.
- Protected hostmask validation.
- Manual channel unban.
- WHOIS timeout and quarantine management.
- Rehash and disconnect handling.
- Legacy binding management.

### Live IRC Testing

Successful live tests include:

- Global Ban creation and removal.
- Channel host and nickname bans.
- Temporary and permanent Channel Bans.
- Automatic kick enforcement.
- Global and Channel conflict protection.
- Banlist display and search.
- Ban reason information.
- Manual channel ban removal.
- Private permission denial.

### Integration Test Results

| Test | Result |
|---|---|
| Global and Channel Conflict Protection | PASS |
| Channel Ban Information and Search | PASS |
| Manual Channel Ban Removal | PASS |
| Global Ban Regression | PASS |
| Combined and Channel Help Commands | PASS |
| Permission Validation | PASS |

Global help content was checked through the combined help command; standalone `!gbanhelp` was not separately exercised in the final live sequence.

### Live Testing Environment

| Component | Environment |
|---|---|
| IRC Network | IRCHistory |
| IRC Daemon | IRCu |
| Eggdrop | 1.10.x |
| Eggdrop Bot | Nemesis |
| Operating System | Debian Linux |
| Administration Client | mIRC for Windows |
| Test Period | December 2026 |

### mIRC Integration Testing

| Functionality | Status |
|---|---|
| Native mIRC Dialog | Tested |
| Global Ban Management | Tested |
| Channel Host Ban | Live Tested |
| Native MODE +b | Live Tested |
| Automatic KICK | Live Tested |
| Channel Unban | Live Tested |
| Native MODE -b | Live Tested |
| Unified Dialog Buttons | Tested |

Not every combination of scope, duration and addon action has been individually documented or verified.

Compatibility with all third-party WHOIS scripts and IRC configurations is not guaranteed.

---

## Security Notes

- Assign +M only to trusted administrators.
- Keep the Eggdrop control channel restricted and use appropriate bot privileges.
- Avoid excessively broad hostmasks and check the intended ban scope.
- Remember that host bans can affect multiple users sharing a hostname or IP address.
- Do not load legacy scripts with conflicting commands or incompatible WHOIS handlers.
- Use Preview Mode when testing addon configuration.
- Keep backups before updating scripts.
- Never publish configured scripts containing passwords, authentication tokens or sensitive information.

---

## Known Limitations

- Global bans apply to Eggdrop-managed channels, not the entire IRC network.
- Conflict protection applies to identical masks; overlapping wildcard masks may not be detected.
- Channel Banlist commands show internally stored channel bans, not global or manual modes.
- Queued IRC mode changes do not guarantee server acceptance.
- Host bans may affect multiple users sharing an IP address.
- Third-party WHOIS scripts may require compatibility changes.
- The mIRC addon requires a functioning Eggdrop implementation.
- Compatibility with every IRC network is not guaranteed.

---

## Project Structure

```text
Ban-System/
├── bansystem.tcl
├── FFX Ban System-mIRC Addon.mrc
├── README.md
├── CHANGELOG.md
├── CREDITS.md
├── LICENSE
└── screenshots/
    ├── global-ban-dialog.png
    ├── channel-ban-dialog.png
    ├── nicklist-menu.png
    ├── channel-menu.png
    └── duration-options.png
```

---

## Project Documentation

| Document | Description |
|---|---|
| [README.md](README.md) | Project overview and documentation |
| [CHANGELOG.md](CHANGELOG.md) | Version history and development changes |
| [CREDITS.md](CREDITS.md) | Historical contributors and acknowledgments |
| [LICENSE](LICENSE) | Copyright and distribution notice |

---

## Version Information

| Component | Version | Testing Status |
|---|---|---|
| FFX Ban System — Eggdrop Tcl | 2.0.0 | Live Tested |
| FFX mIRC Ban System | 1.0.0 | Basic Live Integration Tested |

The Tcl script and companion addon maintain independent version numbers.

Release and licensing status are separate from testing status.

---

## Authors & Contributors

**Original Creator & Coder:**  
rmm (circa 2002)

**Historical Developers & Contributors:**  
Desolator & immortal

**Revision Coder & Current Maintainer:**  
George (aka FireFoX) — 2026

**Project Maintenance:**  
FFX Projects

See [CREDITS.md](CREDITS.md) for attribution.

---

## Bug Reports & Suggestions

Feedback, compatibility reports and feature suggestions are welcome.

Include the component name, version, Eggdrop/Tcl/mIRC versions where relevant, IRC network or daemon type, error messages and reproduction steps.

Never include real credentials, authentication tokens or sensitive server information.

[GitHub Issues](https://github.com/FFXProjects/Eggdrop-TCLs/issues)

---

## License and Distribution

All applicable rights remain with their respective copyright holders.

Public availability of a source file does not establish that historical distribution rights have been secured.

Distribution clearance for the historical Tcl implementation remains pending.

No new open-source or public redistribution license is granted under the current copyright notice.

The modernization of the original scripts does not imply ownership of their historical source code.

See [LICENSE](LICENSE) for licensing information.

---

## Official Websites

- Project Website: [IRCHistory.eu](https://irchistory.eu)
- Developer Website: [FFX Projects](https://ffxprojects.site)
- GitHub Profile: [FFX Projects](https://github.com/FFXProjects)
- GitHub Repository: [Eggdrop-TCLs](https://github.com/FFXProjects/Eggdrop-TCLs)

---

## Developer

**George (aka FireFoX)**

Independent Developer & IRC Enthusiast

Founder of FFX Projects

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Preserving the past, building the future.*

*Where it all begun... IRC is still here.*
