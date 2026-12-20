# Changelog

All notable changes to the FFX Ban System project
will be documented in this file.

The Eggdrop Tcl script and the companion mIRC addon
maintain independent version numbers.

---

## Eggdrop — v2.0.0

**Date:** 2026-12-12  
**Status:** Live Tested  
**Source Availability:** Present in repository  
**Distribution Clearance:** Pending confirmation

### Added

- Unified Global and Channel Ban Management System.
- Single integrated configuration.
- Independent activation of Global and Channel Ban functionality.
- Global Eggdrop permission flag +M.
- Temporary and permanent global host bans.
- Temporary and permanent global nickname bans.
- Temporary and permanent channel host bans.
- Temporary and permanent channel nickname bans.
- Configurable ban durations.
- Global and Channel Banlist pagination.
- Global and Channel Banlist search.
- Detailed ban information.
- Manual channel ban removal.
- Shared asynchronous WHOIS engine.
- WHOIS timeout management.
- Nickname-specific WHOIS quarantine.
- Protected hostmask configuration.
- Bot and staff protection.
- Broad hostmask protection.
- Exact-mask Global and Channel Ban conflict protection.
- Private access denied notifications.
- Automatic saving of banlist changes.
- Partyline activity logging.
- Native mIRC addon integration.
- Combined command help through !banhelp.

### Changed

- Renamed globalban.tcl to bansystem.tcl.
- Integrated legacy ChannelBan and ChannelUnban functionality.
- Replaced hostmask-based authorization with Eggdrop user flags.
- Replaced hardcoded control channels with configurable settings.
- Replaced manual kick and ban enforcement with native
  Eggdrop functionality where applicable.
- Preserved the original !acban command.
- Standardized Channel Ban removal through !acuban.
- Standardized all responses using the [BanSystem] prefix.
- Improved nickname and channel case handling.
- Improved input validation.
- Improved IRC response formatting.
- Reduced unnecessary public messages.
- Moved technical enforcement information to partyline logging.
- Preserved the default Global Ban duration of 1440 minutes.
- Preserved the default Channel Ban duration of 240 minutes.
- Centralized shared functionality to reduce code duplication.
- Modernized the legacy script architecture.
- Revised existing functionality for modern Eggdrop environments.

### Fixed

- Incorrect authorization logic in legacy unban commands.
- Undefined channel variable in the legacy ChannelUnban script.
- Incomplete channel validation.
- Incomplete hostmask validation.
- Uncontrolled manual ban removal.
- Conflicting identical Global and Channel Ban entries.
- Incorrect staff protection matching against Telnet hostmasks.
- WHOIS requests remaining in a blocking quarantine state
  for unrelated nicknames.
- Ambiguous messages for empty banlists.
- Missing Remaining label for temporary bans.
- Missing Duration label for permanent bans.
- Incomplete handling of legacy command bindings.

### Removed

- Hardcoded IRC staff hostmask permissions.
- Redundant global variables.
- Unused date and time variables.
- Repetitive nickname conversion routines.
- Unnecessary manual kick commands.
- Unnecessary public enforcement summaries.
- Dependency on separate legacy GlobalBan, ChannelBan
  and ChannelUnban scripts.

### Command Reference

| Global Command | Channel Command | Description |
|---|---|---|
| `!agban` | `!acban` | Temporary host ban |
| `!pgban` | `!pcban` | Permanent host ban |
| `!anban` | `!cnban` | Temporary nickname ban |
| `!pnban` | `!pcnban` | Permanent nickname ban |
| `!aguban` | `!acuban` | Remove ban |
| `!gbanlist` | `!cbanlist` | Display banlist |
| `!gbansearch` | `!cbansearch` | Search banlist |
| `!banreason` | `!cbanreason` | Display ban information |
| `!gbanhelp` | `!cbanhelp` | Command help |

Combined help command: `!banhelp`

**Total available commands: 19.**

### Default Configuration

| Setting | Default |
|---|---|
| Control channel | #rmmbotlot |
| Required global flag | +M |
| Global Ban duration | 1440 minutes |
| Channel Ban duration | 240 minutes |
| Maximum temporary ban | 43200 minutes |
| WHOIS timeout | 15 seconds |
| Banlist entries per page | 8 |

### Testing

Previously reported simulated Tcl test results:

| Result | Count |
|---|---|
| Passed | 106 |
| Failed | 0 |

These development test results have not been independently
reproduced as part of this changelog update.

Successful live testing includes:

- Global Ban regression testing.
- Channel Ban creation and removal.
- Temporary and permanent Channel Ban testing.
- Native ban and kick enforcement.
- Global to Channel conflict protection.
- Channel to Global conflict protection.
- Manual channel ban removal.
- Banlist display and search.
- Ban information and remaining duration.
- Permission validation and private NOTICE responses.
- Initial mIRC integration testing.

### Final Integration Test Results

| Test | Result |
|---|---|
| Global and Channel Conflict Protection | PASS |
| Channel Ban Information and Search | PASS |
| Manual Channel Ban Removal | PASS |
| Global Ban Regression | PASS |
| Combined and Channel Help Commands | PASS |
| Permission Validation | PASS |

The standalone Global Ban help command was verified
indirectly through the combined help command.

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

No additional code corrections were identified during
the final documented integration tests.

### Known Limitations

- Global bans apply to Eggdrop-managed channels,
  not to the entire IRC network.
- Conflict protection applies to identical banmasks
  and does not guarantee detection of every overlapping mask.
- Channel Banlist commands display internally stored
  channel bans, not global bans or manual IRC modes.
- Queued IRC mode changes do not guarantee server acceptance.
- Host bans may affect multiple users sharing a hostname or IP.
- Compatibility with third-party WHOIS scripts requires testing.
- Compatibility with every IRC network is not guaranteed.

---

## mIRC Addon — v1.0.0

**Date:** 2026-12-12  
**Status:** Basic Live Integration Tested  
**Source Availability:** Present in repository

**Official Filename:** FFX Ban System-mIRC Addon.mrc

### Added

- Native mIRC Ban System dialog.
- Unified Global and Channel Ban management.
- Automatic nickname selection from the Nicklist.
- Optional Channel field for scope selection.
- Ban reason input.
- Configurable ban duration selection.
- Custom ban duration support.
- Permanent ban selection.
- Scope-dependent default durations.
- Exact hostmask input for ban removal.
- Dynamic Global Ban and Channel Ban button.
- Nickname Ban button.
- Remove Ban button.
- Show Banlist button.
- Live ON/OFF toggle.
- Preview Mode.
- Configurable IRC connection profile.
- Configurable control channel.
- Connection and input validation.
- Dynamic channel menu labels.

### Nicklist Menu

- FFX Ban System

### Channel Menu

- Show Banlist (configured control channel)
- Show Ban System Dialog

### Changed During Development

- Replaced multiple administration popups with a
  unified native dialog.
- Removed individual action confirmation dialogs.
- Added direct Live/Preview switching inside the dialog.
- Extended channel menu availability to eligible channels
  on the configured IRC connection.
- Separated Banlist display from dialog activation.
- Enabled ban removal without a selected nickname.
- Integrated Global and Channel Ban operations
  into the same interface.
- Added scope-dependent command routing.
- Renamed the distribution file from ffx-admin.mrc
  to FFX Ban System-mIRC Addon.mrc.

### Fixed

- Incorrect duration validation.
- Invalid duration handling for predefined selections.
- Dialog behavior when no nickname is selected.
- Channel scope validation.
- Prevention of unintended Global Ban fallback.

### Command Integration

| Action | Global Scope | Channel Scope |
|---|---|---|
| Temporary Host Ban | `!agban` | `!acban` |
| Permanent Host Ban | `!pgban` | `!pcban` |
| Temporary Nickname Ban | `!anban` | `!cnban` |
| Permanent Nickname Ban | `!pnban` | `!pcnban` |
| Remove Ban | `!aguban` | `!acuban` |
| Show Banlist | `!gbanlist` | `!cbanlist` |

### Testing

- Native dialog loading confirmed in mIRC.
- Nickname Ban creation and removal confirmed.
- Global Banlist display confirmed.
- Live Channel Host Ban confirmed.
- Native channel ban and kick enforcement confirmed.
- Channel Unban and MODE -b confirmed.
- Unified dialog buttons exercised in the live environment.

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

Not every combination of scope, duration and action
has been individually documented or verified.

### Dependencies

- mIRC for Windows.
- FFX Ban System v2.0.0 installed on Eggdrop.
- Configured IRC connection and control channel.
- Appropriate Eggdrop administrative permissions.

The addon does not replace the Tcl implementation
or bypass Eggdrop permission validation.

---

## Documentation & Repository Integration

**Date:** 2026-12-12

### Added

- Complete project README.
- Installation and configuration instructions.
- Full administrative command reference.
- Command syntax and practical examples.
- Historical project documentation.
- Original author attribution.
- Contributor acknowledgments.
- Security recommendations.
- Known limitations.
- Live integration testing results.
- Copyright and distribution notice.
- Direct component file links.
- Project directory structure.
- Native mIRC interface screenshots.
- Edited context menu illustrations.
- Bug reporting guidelines.

### Screenshots

| Image | Description |
|---|---|
| global-ban-dialog.png | Global Ban administration dialog |
| channel-ban-dialog.png | Channel Ban administration dialog |
| nicklist-menu.png | Edited Nicklist context menu illustration |
| channel-menu.png | Edited Channel context menu illustration |
| duration-options.png | Available ban duration options |

The dialog screenshots were captured from the actual
mIRC addon running in a Windows environment.

The context menu illustrations were simplified
using AI-assisted image editing.

### Repository Updates

- Added the FFX Ban System project directory.
- Added bansystem.tcl v2.0.0.
- Added FFX Ban System-mIRC Addon.mrc v1.0.0.
- Added README.md.
- Added CHANGELOG.md.
- Added CREDITS.md.
- Added LICENSE copyright and distribution notice.
- Added the screenshots directory.
- Updated the main Eggdrop-TCLs repository README.
- Updated project descriptions and repository topics.
- Integrated the Ban System into the Channel Administration
  and Modernized Legacy Scripts collections.
- Revised historical author and contributor attribution.
- Updated credits to acknowledge Desolator & immortal.
- Simplified historical references across project documentation.

### Project Structure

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

### Component Files

- [Eggdrop Tcl v2.0.0](bansystem.tcl)
- [mIRC Addon v1.0.0](FFX%20Ban%20System-mIRC%20Addon.mrc)

### Documentation

- [Project Overview](README.md)
- [Installation Instructions](README.md#installation--eggdrop)
- [Available Commands](README.md#available-commands)
- [Screenshots & User Interface](README.md#screenshots--user-interface)
- [Credits & Acknowledgments](CREDITS.md)
- [Copyright & Distribution Notice](LICENSE)

---

## Project Revival

Originally developed in the early 2000s, the scripts
were maintained and enhanced by successive contributors.

Rediscovered, revived and modernized in 2026
by George (aka FireFoX) under FFX Projects.

The modern revision introduces architectural improvements,
enhanced functionality and compatibility with modern
Eggdrop environments.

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

## Version Summary

| Component | Version | Testing Status |
|---|---|---|
| FFX Ban System — Eggdrop Tcl | 2.0.0 | Live Tested |
| FFX mIRC Ban System | 1.0.0 | Basic Live Integration Tested |

The Tcl implementation and companion mIRC addon
maintain independent version numbers.

---

## License and Distribution

Both component files are currently present
in the repository.

Public availability of the source code does not
constitute confirmation that all historical
distribution rights have been secured.

Public distribution clearance for the historical
Tcl implementation remains subject to clarification.

No open-source or public redistribution license
is granted under the current copyright notice.

The modernization of the original scripts does
not imply ownership of the historical source code.

See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md)
for further information.

---

## Official Websites

- Project Website: https://irchistory.eu
- Developer Website: https://ffxprojects.site
- GitHub: https://github.com/FFXProjects
- Repository: https://github.com/FFXProjects/Eggdrop-TCLs

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Preserving the past, building the future.*

*Where it all begun... IRC is still here.*
