
# 🦊 FFX Eggdrop TCLs & mIRC Addons

**FFX Projects | IRCHistory.eu**

*Preserving the past, building the future.*

A collection of original and carefully modernized Tcl scripts for Eggdrop IRC bots and mIRC addons, developed and maintained by **George (aka FireFoX)** under FFX Projects.

Our mission is to preserve useful IRC technologies while developing modern, lightweight, reliable and maintainable tools for today's IRC communities.

---

## 📚 Project Collection

### Channel Management

| Project | Version | Status |
| --- | --- | --- |
| [FFX Ban System — Eggdrop Tcl](./Channel%20Management/Ban%20System/) | v2.0.0 | Live tested |
| [FFX Ban System — mIRC Addon](./Channel%20Management/Ban%20System/) | v1.0.0 | Live tested |
| [GiveOP & TakeOP](./Channel%20Management/GiveOP/) | v2.0.0 | Live tested |
| [FFX AutoLimit System](./Channel%20Management/AutoLimit/) | v0.1.0-alpha | Alpha |
| [FFX AKA System](./Channel%20Management/AKA%20System/) | v0.1.0-alpha | Alpha |
| [FFX AutoInvite](./Channel%20Management/Command%20Channel%20Invite/) | v0.1.0-alpha | Alpha |
| [FFX KeepOut](./Channel%20Management/KeepOut/) | v0.1.0-alpha | Alpha |

### Entertainment

| Project | Version | Status |
| --- | --- | --- |
| [FFX YouTube](./Entertainment/) | v0.1.0-alpha | Alpha |

### IRCu Scripts

| Project | Version | Status |
| --- | --- | --- |
| [XLogin — Standard](./IRCu%20Scripts/xlogin.tcl) | v2.0.0 | Testing |
| [XLogin — IRC Operator](./IRCu%20Scripts/xlogin-ircop.tcl) | v2.0.0 | Testing |

### Upcoming Projects

| Project | Status |
| --- | --- |
| FFX Eggdrop Control Center — ECC | In Development |
| Additional Eggdrop Tcl Utilities | Planned |
| Integrated FFX Script Management | Planned |

---

## 🛡️ FFX Ban System

An extensive modernization of historical Eggdrop ban management scripts, combined with a separately versioned mIRC companion addon.

### Key Features

- Global and channel ban management.
- Temporary and permanent bans.
- Banlist inspection and search.
- User permission checks.
- Protection mechanisms.
- Integrated mIRC administration tools.

**Eggdrop Tcl version:** v2.0.0

**mIRC Addon version:** v1.0.0

Historical attribution:

- Original creator and coder: rmm (circa 2002).
- Historical developers and contributors: Desolator & immortal.
- Revision coder and current maintainer: George (aka FireFoX).

Historical contributions, copyright and distribution rights are respected. Consult the individual project documentation for distribution information.

[Project documentation](./Channel%20Management/Ban%20System/)

---

## 🔑 GiveOP & TakeOP

Modernized channel operator management utilities for authorized Eggdrop users.

### Key Features

- Channel operator management.
- Permission-based access.
- Native Eggdrop user flags.
- Straightforward configuration.
- Lightweight implementation.

**Version:** v2.0.0

[Project documentation](./Channel%20Management/GiveOP/)

---

## 📊 FFX AutoLimit System

An original automatic channel capacity management system designed to maintain appropriate channel limits according to membership changes and administrator preferences.

### Key Features

- Fixed, percentage and hybrid limit calculation.
- Independent per-channel settings.
- JOIN/PART debounce.
- Configurable cooldown and thresholds.
- JOIN flood protection.
- Temporary freeze.
- Manual override and resume.
- Primary and standby operation.
- Automatic synchronization.
- Keep, remove or restore existing limits when disabled.
- IRC and Partyline management commands.

**Version:** v0.1.0-alpha

**Activation:**

    .chanset #channel +ffxautolimit

**Management:**

    !ffxlimit status
    !ffxlimit help

**Testing:** Live functional testing on IRCHistory and DALnet, with additional mocked Tcl regression tests.

[Source code and full documentation](./Channel%20Management/AutoLimit/)

---

## 👤 FFX AKA System

A lightweight nickname association and historical lookup system for IRC channels.

The script records observed nickname associations using available user and host information.

### Key Features

- Independent monitoring settings per channel.
- Separate permission-controlled query channels.
- Nickname lookup using !aka.
- Private NOTICE replies.
- Local database storage.
- Automatic expiration of historical records.
- No external database required.

Records expire after **60 days of no observed presence in any monitored channel**, rather than 60 days of inactivity.

Results represent possible nickname associations and must not be interpreted as definitive proof of a user's identity.

**Version:** v0.1.0-alpha

**Activation:**

    .chanset #channel +ffxaka
    .chanset #channel +ffxakaquery

**Usage:**

    !aka Nickname

[Source code and full documentation](./Channel%20Management/AKA%20System/)

---

## ✉️ FFX AutoInvite

A lightweight utility that automatically invites authorized users to a configured destination channel when they join an enabled source channel.

### Key Features

- Independent activation per source channel.
- Configurable destination channel.
- Custom local Eggdrop permission flag.
- Automatic INVITE.
- Private NOTICE notification.
- Skips users already present in the destination.
- No external dependencies.

**Version:** v0.1.0-alpha

**Activation:**

    .chanset #channel +ffxautoinvite

Historical reference: Auto Invite Tcl 1.0 by BLaCkShaDoW.

[Source code and full documentation](./Channel%20Management/Command%20Channel%20Invite/)

---

## 🚪 FFX KeepOut

A simple restricted-channel protection utility designed for invite-only and password-protected IRC channels.

### Key Features

- Independent activation per channel.
- Protection for channels with +i and/or +k.
- Global or local flag-based authorization.
- Optional timed channel bans.
- Kick-only default configuration.
- Native Eggdrop ban management.
- JOIN and REJN event support.
- Configurable kick reason.
- No custom timers or external databases.

**Version:** v0.1.0-alpha

**Activation:**

    .chanset #channel +ffxkeepout

Historical reference: keepout.tcl v1.3 by slennox.

[Source code and full documentation](./Channel%20Management/KeepOut/)

---

## 🎮 Entertainment

The Entertainment collection provides lightweight scripts designed to enhance IRC channel interaction, improve content sharing and support community engagement.

All entertainment utilities aim to remain simple, efficient and configurable.

### 🎬 FFX YouTube

A lightweight YouTube metadata utility that automatically displays video information when a supported YouTube link is posted in an enabled IRC channel.

#### Key Features

- Automatic detection of YouTube URLs.
- Support for standard and shortened video links.
- Recognition of Shorts and live video URLs.
- Video title.
- Uploader information.
- Video duration.
- Red-and-white YouTube branding.
- English reply labels.
- Original-language video metadata.
- Nonblocking metadata requests.
- Configurable cooldown and timeout.
- Independent activation per channel.
- No API key required.
- No PHP or external backend server.
- No audio or video downloads.

#### Example

    [YouTube] Queen - Another One Bites the Dust (Official Video Remastered) | Uploaded by: Queen Official | Duration: 3:39

#### Requirements

- Eggdrop with Tcl 8.6 or newer.
- yt-dlp.
- GNU timeout.
- Outbound HTTPS connectivity.

The executable path can be customized for traditional Linux installations and shared hosting environments.

**Version:** v0.1.0-alpha

**Activation:**

    .chanset #channel +ytitle

**Disable:**

    .chanset #channel -ytitle

**Testing:** Live tested on KIRE, including standard URLs, shortened URLs, timestamps, Greek metadata, uploader information and duration. Additional mocked Tcl regression tests passed.

Historical reference: YouTube Title 2.0.5 by BLaCkShaDoW.

[Source code and full documentation](./Entertainment/)

---

## 🌐 IRCu Scripts

Authentication and service-related utilities for compatible IRCu-based environments.

### XLogin — Standard

Authentication utility for standard IRC users.

**Version:** v2.0.0

[Project file](./IRCu%20Scripts/xlogin.tcl)

### XLogin — IRC Operator

Authentication utility designed for IRC operator environments.

**Version:** v2.0.0

[Project file](./IRCu%20Scripts/xlogin-ircop.tcl)

These utilities retain network-specific requirements. Configure authentication settings according to the requirements of your IRC network.

---

## 🥚 FFX Eggdrop Control Center — ECC

**Currently in development**

An advanced mIRC addon designed to provide centralized administration of multiple Eggdrop bots.

ECC brings traditional Eggdrop administration into a modern graphical management environment.

### Current Development and Planned Features

- Multiple independent Eggdrop profiles.
- Simultaneous Partyline connections.
- Centralized connection management.
- Interactive event console.
- Session-based password management.
- Connection monitoring.
- Secure transport improvements.
- User management.
- Channel management.
- Ban management.
- Integrated FFX Tcl script administration.
- Startup scheduling.
- Automated reconnection.

ECC is currently undergoing functional testing. Not all planned features have been implemented.

**One Interface. Multiple Eggdrops. Centralized Control.**

---

## 🛠️ Installation

Each project contains its own installation instructions and configuration requirements.

General installation procedure:

1. Open the desired project directory.
2. Read its individual README.md.
3. Download the appropriate Tcl script.
4. Copy the file to your Eggdrop scripts directory.
5. Configure the script according to your requirements.
6. Add the source line to your Eggdrop configuration file.
7. Rehash or restart your Eggdrop as instructed.
8. Enable the script on the desired channels, where applicable.
9. Verify permissions, settings and functionality before production use.

Always remove previous or competing implementations when migrating to a new script.

---

## ⚙️ Development Philosophy

FFX Projects follows several fundamental design principles:

- Keep scripts lightweight.
- Avoid unnecessary dependencies.
- Use straightforward configuration.
- Respect native Eggdrop functionality.
- Maintain independent channel settings where applicable.
- Prioritize security and reliability.
- Preserve operator control.
- Aim for compatibility with different IRC daemon implementations.
- Provide clear documentation.
- Test projects before public release.

We believe that modernizing IRC does not mean abandoning its original philosophy.

**Keep it simple. Keep it reliable. Keep it alive.**

---

## 🧪 Testing & Compatibility

### Primary Testing Networks

- IRCHistory
- DALnet

### Additional Testing Environment

- IRC4Fun

### Development and Hosting Environments

- Debian Linux
- KIRE Shell Hosting
- Eggdrop 1.10.x
- Tcl 8.6
- mIRC

Projects are developed with cross-IRCd compatibility in mind. However, compatibility with every IRC daemon, network service implementation and Eggdrop configuration cannot be guaranteed.

Alpha releases are functional development releases intended for controlled testing and feedback. Consult individual project documentation for verified functionality and known limitations.

---

## 🔐 Security & Access Control

Where applicable, FFX scripts use native Eggdrop user records, permission flags and channel settings.

Administrators should:

- Grant privileged access only to trusted users.
- Review global and local user flags.
- Test scripts on controlled channels.
- Maintain regular backups.
- Keep Eggdrop and external dependencies updated.
- Avoid publishing passwords, private keys or sensitive configuration values.

Each project defines its own permission requirements.

---

## 📄 Licensing

Licensing is defined separately for each project.

Original FFX projects are generally distributed under the **MIT License**, including:

- FFX AutoLimit System
- FFX AKA System
- FFX AutoInvite
- FFX KeepOut
- FFX YouTube

Historical and modernized projects retain their respective copyright, attribution and distribution requirements.

Always consult the LICENSE and documentation included with each individual project.

FFX Projects respects the contributions of original script authors and the work of the historical IRC development community.

---

## 🤝 Feedback & Contributions

Bug reports, compatibility feedback, suggestions and constructive contributions are always welcome.

When reporting a problem, please include:

- Project name.
- Project version.
- Eggdrop version.
- Tcl version.
- IRC daemon and network.
- Relevant configuration details.
- Steps to reproduce the issue.
- Relevant error messages or logs.

Please remove all sensitive information before submitting a report.

---

## 👨‍💻 Maintainer

**George (aka FireFoX)**

Independent Developer & IRC Enthusiast

Founder of FFX Projects

IRC • Eggdrop • Tcl • mIRC • Linux • Network Engineering

---

## 🔗 Official Websites

- [FFX Projects](https://ffxprojects.site)
- [IRCHistory.eu](https://irchistory.eu)
- [FFX Projects on GitHub](https://github.com/FFXProjects)

---

<h3 align="center">🦊 FFX PROJECTS | IRCHISTORY.EU — 2026</h3>

<p align="center">
  <strong>Connecting to IRC...</strong><br>
  <strong>Connection Established...</strong><br>
  <strong>Welcome Back...</strong>
</p>

<p align="center">
  <em>Respect the past. Build the future.</em>
</p>
