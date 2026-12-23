
# 🦊 FFX Eggdrop TCLs & mIRC Addons

**FFX Projects | IRCHistory.eu**

*Preserving the past, building the future.*

A collection of original and carefully modernized Eggdrop Tcl scripts, mIRC addons and IRC management utilities, developed and maintained by **George (aka FireFoX)** under FFX Projects.

Our mission is to preserve the spirit of IRC while developing lightweight, reliable and maintainable tools for modern IRC environments.

---

## 📂 Project Directory

### Channel Management

| Project | Version | Status |
| --- | --- | --- |
| [FFX AutoLimit System](./Channel%20Management/AutoLimit/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX AKA System](./Channel%20Management/AKA%20System/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX AutoInvite](./Channel%20Management/Command%20Channel%20Invite/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX KeepOut](./Channel%20Management/KeepOut/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX Channel TimeLimit](./Channel%20Management/Help%20Channel%20Timed%20Presence/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX Whois](./Channel%20Management/WHOIS%20Script/) | v0.1.0-alpha | Alpha — Live Tested |
| [GiveOP & TakeOP](./Channel%20Management/GiveOP/) | v2.0.0 | Live Tested |
| [FFX Ban System — Eggdrop Tcl](./Channel%20Management/Ban%20System/) | v2.0.0 | Live Tested |
| [FFX Ban System — mIRC Addon](./Channel%20Management/Ban%20System/) | v1.0.0 | Live Integration Tested |

### Network Management

| Project | Version | Status |
| --- | --- | --- |
| [FFX Services Info](./Network%20Management/Services%20Info/) | v0.1.0-alpha | Alpha — Live Tested |
| [FFX Report System](./Network%20Management/Report%20System/) | v0.1.0-alpha | Alpha — Live Tested |

### Entertainment

| Project | Version | Status |
| --- | --- | --- |
| [FFX YouTube](./Entertainment/YouTube/) | v0.1.0-alpha | Alpha — Live Tested |

### IRCu Scripts

| Project | Version | Status |
| --- | --- | --- |
| [XLogin — Standard](./IRCu%20Scripts/XLogin/xlogin.tcl) | v2.0.0 | Testing |
| [XLogin — IRC Operator](./IRCu%20Scripts/XLogin/xlogin-ircop.tcl) | v2.0.0 | Testing |

---

## 🆕 Latest Release

### FFX Report System v0.1.0-alpha

**Release date:** December 23, 2026

A centralized channel report and staff acknowledgement system designed for IRC networks and communities.

Featuring configurable reporting channels, rolling rate limits, permission-based acknowledgements and self-report protection.

Live-tested on DALnet.

**54/54 mocked Tcl regression assertions passed.**

[Source Code](./Network%20Management/Report%20System/FFX-Report-v0.1.0-alpha.tcl) | [Documentation](./Network%20Management/Report%20System/README.md) | [Release Notes](./Network%20Management/Report%20System/RELEASE-NOTES.md)

---

# Channel Management

## FFX AutoLimit System

**Version:** v0.1.0-alpha

An original automatic channel capacity management system for Eggdrop, dynamically adjusting the IRC channel limit (+l).

### Features

- Fixed, percentage and hybrid limit calculation.
- Independent per-channel configuration.
- Minimum and maximum channel limits.
- Configurable minimum free-slot buffer.
- Periodic checks and JOIN/PART debounce.
- Cooldown and configurable adjustment thresholds.
- JOIN flood detection and temporary freeze.
- Manual operator override and resume.
- Primary and standby operation.
- Keep, remove or restore behavior when disabled.
- Partyline and IRC management commands.
- Channel synchronization and operator status safeguards.

### Activation

```text
.chanset #channel +ffxautolimit
```

### Commands

```text
!ffxlimit status
!ffxlimit on
!ffxlimit off
!ffxlimit resume
```

**Testing:** IRCHistory and DALnet.

[Source code and documentation](./Channel%20Management/AutoLimit/)

---

## FFX AKA System

**Version:** v0.1.0-alpha

A lightweight nickname association utility designed for authorized IRC channel management.

### Features

- Nickname history based on observed IRC presence.
- Account-based associations where supported.
- Exact user@host fallback.
- Independent monitoring and query activation.
- Private NOTICE responses.
- Configurable authorization flag.
- Independent database per bot and network.
- Automatic record expiration.
- No external database required.

Records expire after **60 days of no observed presence in any monitored channel**, rather than 60 days of inactivity.

Results represent observed associations, not definitive proof of a user's identity.

### Activation

```text
.chanset #channel +ffxaka
.chanset #channel +ffxakaquery
```

### Usage

```text
!aka Nickname
```

**Default query permission:** Global custom flag +M.

[Source code and documentation](./Channel%20Management/AKA%20System/)

---

## FFX AutoInvite

**Version:** v0.1.0-alpha

A simple automatic invitation utility for command channels, staff channels and other restricted IRC environments.

### Features

- Automatic invitation on JOIN.
- Configurable destination channel.
- Local Eggdrop permission flag.
- Per-channel opt-in activation.
- Prevents invitations to users already present in the destination.
- Checks bot presence and operator status.
- Private invitation notification.
- No timers or database.

### Activation

```text
.chanset #channel +ffxautoinvite
```

**Default permission:** Local custom flag +I on the source channel.

### Historical Reference

Auto Invite Tcl 1.0 by **BLaCkShaDoW Productions**.

[Source code and documentation](./Channel%20Management/Command%20Channel%20Invite/)

---

## FFX KeepOut

**Version:** v0.1.0-alpha

A lightweight restricted-channel protection utility for invite-only (+i) and keyed (+k) IRC channels.

### Features

- Automatic unauthorized JOIN detection.
- Support for restricted +i and +k channels.
- JOIN and netsplit rejoin event handling.
- Global or local authorization flags.
- Kick-only or temporary ban operation.
- Configurable ban duration and mask type.
- Native Eggdrop ban expiration.
- Integration with FFX AutoInvite.

### Activation

```text
.chanset #channel +ffxkeepout
```

**Default authorization:** Global or local custom flag +I.

### Historical Reference

keepout.tcl v1.3, written by **slennox**, May 27, 2000.

[Source code and documentation](./Channel%20Management/KeepOut/)

---

## FFX Channel TimeLimit

**Version:** v0.1.0-alpha

A specialized session management utility for IRC help channels.

The script helps maintain channel availability by applying configurable time limits to users waiting for assistance.

### Features

- Configurable initial session duration.
- Private session notifications.
- Session continuation after PART and JOIN.
- Automatic session cancellation when a user receives +v.
- Configurable departure period after -v.
- Helper exemptions.
- Temporary bans upon session expiration.
- Ban enforcement even if a visitor leaves before their session expires.
- Pending enforcement when the bot loses operator status.
- Owner notifications when operator status is lost.
- Humorous channel reminder requesting restoration of operator status.

### Default Configuration

| Setting | Default |
| --- | --- |
| Initial session duration | 20 minutes |
| Post-voice departure period | 10 minutes |
| Temporary ban duration | 20 minutes |
| Helper exemption | Global or local +H |

### Activation

```text
.chanset #channel +ffxtimelimit
```

### Partyline Command

```text
.ffxtimelimitstatus
```

### Historical Credits

Originally developed in 2012 by **jack3**, with contributions and testing by **George (aka FireFoX)**.

Modernized under FFX Projects.

[Source code and documentation](./Channel%20Management/Help%20Channel%20Timed%20Presence/)

---

## FFX Whois

**Version:** v0.1.0-alpha

A lightweight, English-language WHOIS utility that delivers selected IRC WHOIS information through private NOTICE.

### Features

- Simple !whois command.
- Channel-specific activation.
- Original WHOIS color formatting.
- Host and realname information.
- Server information.
- Channel membership information, when returned by the IRC server.
- Idle and connection time information.
- Registration and away information.
- Additional WHOIS numeric support.
- Humorous self-WHOIS and bot-WHOIS responses.
- Request correlation, cooldown and timeout protection.

### Activation

```text
.chanset #channel +whois
```

### Usage

```text
!whois Nickname
```

### Historical Reference

whois.tcl by **Ford_Lawnmower**.

[Source code and documentation](./Channel%20Management/WHOIS%20Script/)

---

## GiveOP & TakeOP

**Version:** v2.0.0

Modernized channel operator management utilities for authorized Eggdrop users.

### Features

- IRC channel operator management.
- Controlled permission-based access.
- Native Eggdrop user record integration.
- Operator assignment and removal.

**Access:** Global custom flag +M.

[Source code and documentation](./Channel%20Management/GiveOP/)

---

## FFX Ban System

**Eggdrop Tcl:** v2.0.0  
**mIRC Addon:** v1.0.0

A modernization of historical IRC ban management utilities, together with a separately versioned mIRC companion addon.

### Features

- Global and channel-specific Eggdrop ban management.
- Temporary and permanent bans.
- Ban list inspection.
- Ban searches.
- Permission checks and protection mechanisms.
- Integrated mIRC management controls.

### Historical Credits

- **Original creator and coder:** rmm, circa 2002.
- **Historical developers and contributors:** Desolator & immortal.
- **Revision coder and current maintainer:** George (aka FireFoX).

Historical contributions, copyright notices and distribution rights are respected.

[Project documentation and credits](./Channel%20Management/Ban%20System/)

---

# Network Management

## FFX Services Info

**Version:** v0.1.0-alpha

An original IRC registration services information system featuring automatic service discovery and a unified INFO interface.

The script automatically identifies the available registration services and selects the appropriate lookup method.

### Supported Service Families

| Service Family | Detection | INFO Compatibility |
| --- | --- | --- |
| GNUWorld / CService | Supported | Live Tested |
| DALnet Services | Supported | Live Tested |
| Anope | Supported | Pending further live testing |
| Atheme | Supported | Pending further live testing |
| Xtheme | Supported | Pending further live testing |

### Features

- Automatic service discovery when the bot connects.
- VERSION-based service identification.
- WHOIS-based service detection.
- Automatic service server discovery.
- GNUWorld X INFO and CHANINFO support.
- NickServ and ChanServ INFO support.
- Automatic full service addressing for DALnet.
- Nickname, username and channel registration information.
- INVISIBLE and language flag recognition.
- Non-expiring nickname recognition.
- Service-specific responses for unregistered targets.
- Private NOTICE output.
- Verified service host configuration.
- Request cooldown and timeout protection.
- Global owner notifications on failed detection.
- Configurable command channel notifications.
- Automatic HALT ALL mode when supported services cannot be detected.

### Automatic Detection

The bot attempts to identify available services through:

```text
VERSION services*
WHOIS X
WHOIS NickServ
WHOIS ChanServ
```

When necessary, the bot requests the version of the service server discovered through WHOIS.

A missing VERSION response does not automatically prevent service classification.

### Service Routing

| Service Family | Username / Nickname | Channel |
| --- | --- | --- |
| GNUWorld | X INFO | X CHANINFO |
| DALnet | NickServ@services.dal.net INFO | ChanServ@services.dal.net INFO |
| Other NickServ / ChanServ services | NickServ INFO | ChanServ INFO |

### Activation

```text
.chanset #channel +ffxinfo
```

### Usage

```text
!info Nickname
!info Username
!info #channel
```

GNUWorld lookups require a registered X username, which may differ from the current IRC nickname.

### Partyline Commands

```text
.ffxinfostatus
.ffxinfodetect
```

These commands are restricted to global Eggdrop owners.

### Privacy and Security

- Results are delivered exclusively through private NOTICE.
- Only recognized registration information is returned.
- Private or unrecognized service fields are not forwarded.
- Address output is disabled by default.
- GNUWorld INVISIBLE restrictions are respected.
- Service replies are checked against configured trusted identities.
- No service passwords are stored by the script.
- No database or external executable is required.

Service identity checks are based on configured hostmasks, not cryptographic authentication.

### Testing

Successfully live-tested on:

- **IRCHistory — GNUWorld / CService**
- **DALnet — NickServ / ChanServ**

**94/94 mocked Tcl regression assertions passed.**

Additional visible GNUWorld account fields, live owner alert delivery and broader service compatibility remain under development.

[Source code and documentation](./Network%20Management/Services%20Info/)

---

## FFX Report System

**Version:** v0.1.0-alpha

A lightweight centralized channel report and acknowledgement system for IRC networks, help channels and network management teams.

Users can request staff assistance from a designated help channel, while authorized staff receive and acknowledge reports from a separate staff channel.

### Features

- Configurable centralized help channel.
- Configurable staff channel.
- Per-channel report eligibility.
- Case-insensitive IRC channel matching.
- Maximum of three reports per target channel within ten minutes.
- Configurable rolling rate limit.
- Private submission confirmations.
- Staff acknowledgement restricted to local Eggdrop +o.
- One public acknowledgement per reported channel.
- One private acknowledgement NOTICE per recognized reporter.
- Automatic pending report expiration.
- Nickname change tracking.
- Humorous self-report response.
- Temporary suppression of repeated invalid nickname reports.
- No automatic kicks or bans.
- No database or external dependencies.

### Default Configuration

| Setting | Default |
| --- | --- |
| Maximum reports per channel | 3 |
| Rolling report window | 10 minutes |
| Pending report lifetime | 60 minutes |
| Self-report cooldown | 2 minutes |
| Staff acknowledgement permission | Local +o |

### Channel Configuration

Define the centralized reporting channels:

```tcl
variable help_channel "#YourHelpChannel"
variable staff_channel "#YourStaffChannel"
```

Enable reporting for the desired channels:

```text
.chanset #channel +chanreport
```

The +chanreport flag determines whether a channel can be reported.

Report submission remains restricted to the configured help channel.

### Report Submission

```text
!report #channel Reason
```

The staff receives a report containing the requester's nickname, the reported channel and the supplied reason.

The requester receives a private confirmation.

### Staff Acknowledgement

```text
!repack #channel
```

This command is restricted to users with the local Eggdrop +o flag in the staff channel.

```text
.chattr Handle |+o #StaffChannel
```

All pending reports for the specified channel are acknowledged together.

The help channel receives one public acknowledgement, and each eligible reporter receives one private NOTICE.

Acknowledgement confirms receipt of the reports, not resolution of the reported issue.

### Anti-Abuse Protection

- Maximum of three accepted reports per target channel in a rolling ten-minute period.
- Acknowledgement does not reset the rate limit.
- Unknown or disabled channels are rejected.
- Nickname reports are not accepted.
- Missing reasons are rejected.
- Invalid requests do not consume report quota.
- Self-report attempts trigger a humorous response and a two-minute cooldown on non-channel reports.
- Valid channel reports remain available during that cooldown.

### Example Self-Report Response

```text
[FFX Report] hmmm Nickname, it seems like you want to report yourself. I get it you are honest but please!
```

### Privacy

Reports are forwarded only to the configured staff channel. Raw reporter hostmasks are not included in forwarded messages.

Pending records are stored in memory and automatically expire. No persistent report database is created.

Private acknowledgement notices require the reporter to remain recognizable in the help channel.

### Historical Credits

Historical origin: **IrCQNet ChanOps Report System**.

- **Original author:** Unknown; possibly rmm.
- **Historical revision:** George (aka FireFoX), 2012.
- **Independent modern implementation:** FireFoX / FFX Projects, 2026.

### Testing

Core functionality successfully live-tested on DALnet.

**54/54 mocked Tcl regression assertions passed.**

Broader IRCd compatibility remains pending live verification.

[Source code and documentation](./Network%20Management/Report%20System/)

---

# Entertainment

## FFX YouTube

**Version:** v0.1.0-alpha

A lightweight YouTube metadata utility for Eggdrop.

When a supported YouTube link is posted in an enabled channel, the bot retrieves selected video information and displays it in the channel.

### Features

- Video title.
- Uploader or channel name.
- Video duration.
- English-language output.
- YouTube-inspired IRC color formatting.
- Support for standard and shortened video URLs.
- Support for recognized Shorts and live video URL formats.
- Non-blocking metadata retrieval.
- Request cooldown and timeout protection.
- No YouTube API key required.
- No database or video downloads.

### Example Output

```text
[YouTube] Example Video | Uploaded by: Example Channel | Duration: 3:39
```

### Activation

```text
.chanset #channel +ytitle
```

### Additional Requirements

- yt-dlp.
- GNU timeout.
- Outbound HTTPS connectivity.

### Historical Reference

YouTube Title 2.0.5 by **BLaCkShaDoW**.

[Source code and documentation](./Entertainment/YouTube/)

---

# IRCu Scripts

## XLogin

**Version:** v2.0.0

Authentication utilities designed for IRCu and compatible GNUWorld/CService environments.

### Available Editions

- [XLogin — Standard Edition](./IRCu%20Scripts/XLogin/xlogin.tcl)
- [XLogin — IRC Operator Edition](./IRCu%20Scripts/XLogin/xlogin-ircop.tcl)

Both editions retain their individual, network-specific authentication requirements.

**Status:** Testing.

Configure authentication credentials carefully and use the edition appropriate for your network permissions.

[Source code and documentation](./IRCu%20Scripts/XLogin/)

---

# 🚧 Projects Under Development

## FFX Eggdrop Control Center — ECC

**Current development version:** v0.3.0-dev.3d

The FFX Eggdrop Control Center is an independent mIRC addon designed to manage multiple Eggdrop bots through a unified graphical environment.

ECC establishes independent socket connections to each bot's Partyline listener rather than relying on traditional DCC CHAT sessions.

### Current Development Features

- Independent Eggdrop connection profiles.
- Multiple simultaneous Partyline connections.
- Connection state management.
- Interactive @ECC console.
- Connect, Disconnect and Reconnect controls.
- Connect All and Disconnect All.
- Session-only password management.
- Independent authentication and connection timers.
- Background connection persistence.
- Connection logging and diagnostics.
- Compatibility with SSH-forwarded Partyline connections.

### Planned Features

- Enhanced user management.
- Channel management.
- Ban management.
- Integrated FFX Tcl addon controls.
- Advanced connection scheduling.
- Automated health monitoring.
- Secure permanent credential storage.
- Verified TLS authentication.

TLS authentication remains locked pending successful peer identity and hostname verification.

ECC is currently under active development and is not included in the public alpha release catalog.

---

# 🔐 Access Control

FFX scripts use Eggdrop's native user records, channel settings and permission flags.

| Flag | Purpose |
| --- | --- |
| +M | Custom management or authorized lookup permission, depending on the project |
| +N | Custom permission used by supported legacy management utilities |
| +I | Invitation or restricted-channel access permission |
| +H | Help channel helper exemption |
| +n | Native Eggdrop owner permission |
| +m | Native Eggdrop master permission |
| +o | Native Eggdrop operator permission |
| +f | Native Eggdrop Friend flag |

Custom flags are case-sensitive and are not interchangeable with native lowercase Eggdrop flags.

Global permissions and channel-specific permissions are independent where required by the individual project.

Always consult the individual project documentation before assigning permissions.

---

# 🛠️ Installation

1. Open the desired project directory.
2. Read its README, requirements, license and release notes.
3. Download the appropriate Tcl script.
4. Copy the file to the Eggdrop scripts directory.
5. Configure the script's settings.
6. Add the source directive to the Eggdrop configuration.
7. Rehash or restart the bot as instructed.
8. Enable the required channel flags.
9. Verify behavior in a controlled environment.

Example:

```tcl
source scripts/FFX-Report-v0.1.0-alpha.tcl
```

Example channel activation:

```text
.chanset #channel +chanreport
```

Use the appropriate Eggdrop save commands to persist user and channel settings.

Avoid loading multiple scripts that perform the same automated management task.

---

# 💻 General Requirements

- Eggdrop 1.10.x or compatible version where documented.
- Tcl 8.6 or newer for modern FFX Tcl releases.
- Appropriate Eggdrop modules.
- Configured IRC channels.
- Suitable permissions and bot operator status where required.
- Compatible mIRC version for mIRC addons.

Additional requirements are documented individually for each project.

---

# 🧪 Testing & Compatibility

Primary testing networks:

- **IRCHistory**
- **DALnet**

Additional testing environments:

- **IRC4Fun**
- Private IRC development environments.

FFX projects are designed with portability, maintainability and broad IRC compatibility in mind.

However, IRC daemons, registration services and Eggdrop configurations may behave differently.

Live testing on one network does not guarantee identical behavior on every other network.

### Release Status

| Status | Meaning |
| --- | --- |
| Development | Active development and feature implementation |
| Testing | Functional testing in progress |
| Alpha | Initial public release with verified core functionality |
| Live Tested | Functionality verified in a real IRC environment |
| Stable | Release considered suitable for general production use |

Alpha software should initially be deployed in controlled environments.

---

# 🛡️ Security & Privacy

- Restrict administrative permissions to trusted users.
- Avoid unnecessarily broad Eggdrop hostmasks.
- Configure service identities carefully.
- Protect bot userfiles, databases and credentials.
- Do not publish private configuration files.
- Keep IRC monitoring limited to authorized channels.
- Restrict reporting and staff channels to appropriate management scopes.
- Respect network policies and user privacy.
- Use secure connectivity wherever supported.
- Review historical scripts before deployment.
- Keep backups before upgrading production bots.

No real passwords, private keys or sensitive connection credentials should be committed to this repository.

---

# 📜 Licensing & Historical Credits

Licensing is defined separately for each project.

Original FFX alpha implementations are distributed under their included licenses, generally the MIT License.

Historical references, contributing developers and original creators remain credited in the applicable project documentation.

Where historical authorship is uncertain, it is identified as unconfirmed rather than attributed without evidence.

We believe that preserving IRC software history also means respecting the people who contributed to it.

---

# 🐛 Bug Reports & Feedback

Bug reports, compatibility reports, suggestions and constructive contributions are welcome.

Please include:

- Project name and version.
- Eggdrop or mIRC version.
- Tcl version, where applicable.
- IRC network and IRC daemon.
- Registration services implementation, where relevant.
- Steps to reproduce the issue.
- Relevant sanitized error messages.

[Report an issue](https://github.com/FFXProjects/Eggdrop-TCLs-And-mIRC-Addons/issues)

Never include actual passwords, private credentials or sensitive user information in public bug reports.

---

# 👤 Maintainer

**George (aka FireFoX)**

Independent Developer | IRC Enthusiast | Founder of FFX Projects

Developing new IRC tools, modernizing historical utilities and preserving the IRC experience.

---

# 🌐 Official Websites

- [FFX Projects](https://ffxprojects.site)
- [IRCHistory.eu](https://irchistory.eu)
- [FFX Projects on GitHub](https://github.com/FFXProjects)

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Where it all begun... IRC is still here.*

```text
Connecting to IRC...
Connection Established...
Welcome Back...
```
