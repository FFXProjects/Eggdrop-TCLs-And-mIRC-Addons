
# 🦊 FFX Eggdrop TCLs & mIRC Addons

**FFX Projects | IRCHistory.eu**

*Preserving the past. Building the future.*

A collection of original and carefully modernized Tcl scripts for Eggdrop IRC bots, mIRC addons and IRC network administration tools, developed and maintained by **George (aka FireFoX)** under FFX Projects.

Our mission is to preserve the spirit of classic IRC while developing reliable, lightweight and maintainable tools for modern IRC environments.

---

## 📚 Project Collection

### Channel Management

| Project | Version | Status |
|---|---|---|
| [FFX AutoLimit System](./Channel%20Management/AutoLimit/) | v0.1.0-alpha | Alpha — Live tested |
| [FFX AKA System](./Channel%20Management/AKA%20System/) | v0.1.0-alpha | Alpha — Live tested |
| [FFX AutoInvite](./Channel%20Management/Command%20Channel%20Invite/) | v0.1.0-alpha | Alpha — Live tested |
| [FFX KeepOut](./Channel%20Management/KeepOut/) | v0.1.0-alpha | Alpha — Live tested |
| [FFX Channel TimeLimit](./Channel%20Management/Help%20Channel%20Timed%20Presence/) | v0.1.0-alpha | Alpha — Live tested |
| [FFX Whois](./Channel%20Management/WHOIS%20Script/) | v0.1.0-alpha | Alpha — Live tested |
| [GiveOP & TakeOP](./Channel%20Management/GiveOP/) | v2.0.0 | Live tested |
| [FFX Ban System — Eggdrop Tcl](./Channel%20Management/Ban%20System/) | v2.0.0 | Live tested |
| [FFX Ban System — mIRC Addon](./Channel%20Management/Ban%20System/) | v1.0.0 | Basic integration tested |

### Entertainment

| Project | Version | Status |
|---|---|---|
| [FFX YouTube](./Entertainment/YouTube/) | v0.1.0-alpha | Alpha — Live tested |

### IRCu Scripts

| Project | Version | Status |
|---|---|---|
| [XLogin — Standard](./IRCu%20Scripts/XLogin/xlogin.tcl) | v2.0.0 | Testing |
| [XLogin — IRC Operator](./IRCu%20Scripts/XLogin/xlogin-ircop.tcl) | v2.0.0 | Testing |

### Upcoming Projects

| Project | Status |
|---|---|
| FFX Eggdrop Control Center (ECC) | Active development |

---

## FFX AutoLimit System

**Latest release: v0.1.0-alpha**

An advanced automatic channel capacity management system designed to maintain appropriate channel limits (+l) while respecting operator decisions and changing channel conditions.

### Features

- Fixed capacity calculation
- Percentage-based capacity calculation
- Hybrid calculation mode
- Independent per-channel settings
- Configurable minimum and maximum channel limits
- Minimum available slot protection
- JOIN/PART debounce
- Configurable cooldown periods
- Adjustable update thresholds
- JOIN flood detection and temporary freeze
- Manual operator override and resume
- Primary and standby bot operation
- Configurable disable behavior
- IRC and Partyline management commands
- Read-only preview and simulation
- Native Eggdrop channel setting persistence

### Activation

```text
.chanset #channel +ffxautolimit
```

### Commands

```text
.ffxlimit #channel status
.ffxlimit #channel help
.ffxlimitcheck #channel
.ffxlimitcheck #channel 100
```

IRC channel command:

```text
!ffxlimit help
```

**Testing:** Live-tested on IRCHistory and DALnet.

**License:** MIT.

[Source code and documentation](./Channel%20Management/AutoLimit/)

---

## FFX AKA System

**Latest release: v0.1.0-alpha**

A lightweight nickname history and association system that allows authorized users to discover previously observed IRC nicknames.

### Features

- Exact nickname lookup
- Possible user@host associations
- Account-based associations when supported
- Independent monitoring and query channel flags
- Configurable authorized access
- Private NOTICE replies
- Separate databases per bot and network
- Persistent local storage
- Automatic record expiration
- No external database requirements

Records expire after **60 days of no observed user presence in any monitored channel**.

Nickname associations represent observed evidence and should not be treated as definitive proof of a user's identity.

### Activation

Enable monitoring:

```text
.chanset #channel +ffxaka
```

Enable authorized queries:

```text
.chanset #channel +ffxakaquery
```

Grant access:

```text
.chattr Handle +M
```

### Usage

```text
!aka Nickname
```

**Testing:** Live-tested on DALnet using user@host associations. Additional IRCd and account-based live testing remains pending.

**Historical reference:** Ford_Lawnmower's AKA script.

**License:** MIT for the independent FFX implementation.

[Source code and documentation](./Channel%20Management/AKA%20System/)

---

## FFX AutoInvite — Command Channel Invite

**Latest release: v0.1.0-alpha**

A simple automatic invitation system for authorized users joining IRC channels.

The script invites recognized users with the required local Eggdrop flag to a predefined destination channel.

### Features

- Lightweight event-driven implementation
- Configurable destination channel
- Independent activation per source channel
- Local Eggdrop flag authorization
- Default custom access flag: +I
- Destination operator status verification
- Skips users already present in the destination
- Private invitation notifications
- No additional timers
- No database or external dependencies

### Activation

```text
.chanset #channel +ffxautoinvite
```

### Grant Access

```text
.chattr Handle |+I #channel
```

The required flag must be assigned on the source channel.

**Historical reference:** Auto Invite Tcl 1.0 by BLaCkShaDoW Productions.

**Testing:** Live-tested on DALnet.

**License:** MIT for the independent FFX implementation.

[Source code and documentation](./Channel%20Management/Command%20Channel%20Invite/)

---

## FFX KeepOut

**Latest release: v0.1.0-alpha**

A lightweight restricted-channel protection system for invite-only and password-protected IRC channels.

Designed to prevent unauthorized access to private, administrative and bot command channels.

### Features

- Invite-only channel protection (+i)
- Key-protected channel support (+k)
- Independent per-channel activation
- Global or local custom flag authorization
- Configurable authorization flag
- Default access flag: +I
- Kick-only default behavior
- Optional temporary channel bans
- Configurable ban mask type
- Automatic ban expiration through Eggdrop
- JOIN and netsplit return event support
- No external Tcl libraries
- No custom timers or databases

### Activation

```text
.chanset #channel +ffxkeepout
```

### Grant Access

Global authorization:

```text
.chattr Handle +I
```

Or channel-specific authorization:

```text
.chattr Handle |+I #channel
```

Always grant access to authorized users before enabling protection.

**Historical reference:** keepout.tcl v1.3, written by slennox in 2000.

**Testing:** Live-tested on DALnet. Actual netsplit behavior and additional IRCds remain pending live verification.

**License:** MIT for the independent FFX implementation.

[Source code and documentation](./Channel%20Management/KeepOut/)

---

## FFX Channel TimeLimit — Help Channel Timed Presence

**Latest release: v0.1.0-alpha**

A lightweight session management system designed specifically for IRC Help Channels.

Visitors are granted a predefined amount of time to receive assistance. When a helper voices a visitor, the countdown is cancelled. Once voice is removed, a new grace period begins, allowing the visitor to leave the channel.

### Features

- Single configurable Help Channel
- Initial visitor countdown
- Configurable post-voice grace period
- Automatic countdown cancellation on +v
- Automatic grace countdown on -v
- Global or local Helper flag exemption (+H)
- Private welcome and warning notices
- Countdown preservation across PART and rejoin events
- Nickname change handling
- Temporary channel bans
- Automatic native Eggdrop ban expiration
- Operator status monitoring
- Public notification when the bot loses +o
- Private notifications to visible global owners
- Deferred enforcement while the bot is not opped
- Automatic enforcement recovery when operator status is restored
- Owner-only Partyline diagnostics
- One lightweight periodic scheduler
- No external dependencies or separate database

### Default Settings

| Setting | Default |
|---|---|
| Initial visitor time | 20 minutes |
| Post-voice grace period | 10 minutes |
| Warning threshold | 5 minutes |
| Temporary ban duration | 20 minutes |
| Helper exemption flag | +H |

All timing values are configurable.

### Activation

Configure your Help Channel inside the Tcl file, then enable it:

```text
.chanset #channel +ffxtimelimit
```

### Helper Authorization

Global Helper:

```text
.chattr Handle +H
```

Channel-specific Helper:

```text
.chattr Handle |+H #channel
```

Administrators can combine Helper authorization with Eggdrop's native autovoice settings.

Helpers remain exempt even when they lose voice.

### Partyline Commands

```text
.ffxtimelimitstatus
.ffxtimelimitstatus Nickname
```

### Operator Protection

When the bot loses operator status, it announces:

> Hey... hmmm. Where is my @? Bring it back to me! :)

Expired sessions remain pending until the bot regains operator status.

### Credits

- **Original developer:** jack3
- **Original requirements and contributions:** George (cr0ntab)
- **Modern implementation and maintainer:** George (aka FireFoX)

The original script was developed in 2012. The modernized FFX implementation was developed with the original author's general permission, as confirmed by George.

**Testing:** Live-tested on DALnet. All 45 mocked Tcl regression assertions passed. Additional IRCd testing remains pending.

**License:** MIT for the modern FFX implementation and documentation.

[Source code and documentation](./Channel%20Management/Help%20Channel%20Timed%20Presence/)

---

## FFX Whois

**Latest release: v0.1.0-alpha**

A lightweight IRC WHOIS utility designed to provide nickname information through private NOTICE messages without flooding the channel.

The modern implementation preserves the original WHOIS script's color palette and all thirteen supported IRC numerics while introducing safer request handling and a little IRC humor.

### Features

- Simple !whois command
- Independent per-channel activation
- Private NOTICE replies
- Original WHOIS color formatting
- Host and ident information
- Realname information
- Connected IRC server
- Visible channel membership
- Connection and idle time when supplied by the IRCd
- Away status and messages
- IRC Operator information
- Registered nickname information
- Secure connection information
- Additional IRCd-specific WHOIS notes
- Unknown nickname handling
- Single active WHOIS request per bot
- Configurable request timeout and cooldown
- Requester presence and user@host validation
- Humorous self-WHOIS and bot-WHOIS responses
- No database or external dependencies

### Default Settings

| Setting | Default |
|---|---|
| Request timeout | 20 seconds |
| Cooldown | 5 seconds |
| WHOIS response type | Private NOTICE |
| Special responses | Public channel messages |

### Activation

```text
.chanset #channel +whois
```

### Usage

```text
!whois Nickname
```

Example response:

```text
[Whois] Host: ExampleNick (ident@example.invalid) Realname: Example User
[Whois] Channels: @#help #chat
[Whois] Server: irc.example.invalid
[Whois] Services: Registered Nick
```

The available information depends on the IRC daemon, the target user's visibility and the numerics returned by the server.

### Special Responses

When users attempt to WHOIS themselves:

> Hmmm Nickname why are you trying to /whois yourself? Need reassurance? :P

When users attempt to WHOIS the bot:

> Hmmm Nickname i am right here you know! Try /whois BotNick you may be surprised!!!

The script automatically substitutes the actual user and bot nicknames.

These two public responses do not initiate an actual WHOIS request.

### Credits

- **Historical reference:** whois.tcl by Ford_Lawnmower.
- **Independent FFX implementation:** George (aka FireFoX).

**Testing:** Live-tested on DALnet. Private replies, normal and unknown nickname responses, and both special messages were successfully verified. All 74 mocked Tcl regression assertions passed.

Additional numerics and IRCds remain pending broader live verification.

**License:** MIT for the independent FFX implementation.

[Source code and documentation](./Channel%20Management/WHOIS%20Script/)

---

## GiveOP & TakeOP

**Latest version: v2.0.0**

Modernized channel operator management utilities for authorized Eggdrop users.

### Features

- Controlled operator assignment
- Operator removal
- Eggdrop user record integration
- Permission-based access
- Global custom authorization flag +M
- Channel operator management

**Status:** Live tested.

[Project documentation](./Channel%20Management/GiveOP/)

---

## FFX Ban System

An advanced modernization of historical Eggdrop ban management utilities, accompanied by a dedicated mIRC addon.

### Eggdrop Tcl — v2.0.0

- Centralized ban management
- Global and channel-specific bans
- Temporary and permanent bans
- Banlist inspection and search
- Permission-based administration
- Native Eggdrop ban management
- Protection mechanisms

### mIRC Addon — v1.0.0

- Graphical ban management controls
- Integration with the Eggdrop Ban System
- Simplified access to ban management functions

### Historical Credits

- **Original creator and coder:** rmm (circa 2002)
- **Historical developers and contributors:** Desolator & immortal
- **Revision coder and current maintainer:** George (aka FireFoX)

Historical contributions, copyright and distribution conditions are respected.

For licensing and distribution information, refer to the individual project documentation.

[Source code, documentation and credits](./Channel%20Management/Ban%20System/)

---

## FFX YouTube

**Latest release: v0.1.0-alpha**

A modern, lightweight YouTube metadata utility for Eggdrop IRC bots.

Automatically detects YouTube video links posted in enabled channels and displays useful video information.

### Features

- Automatic YouTube link detection
- Standard video URL support
- Short youtu.be URL support
- Shorts and live video URL recognition
- Video title
- Uploader or channel name
- Video duration
- English reply labels
- Original metadata language preservation
- Red-and-white YouTube IRC branding
- Nonblocking metadata requests
- Configurable request cooldown and timeout
- No API key
- No PHP backend
- No external database
- No video or audio downloads

### Requirements

- Eggdrop with Tcl 8.6 or newer
- yt-dlp
- GNU timeout
- Outbound HTTPS connectivity

### Activation

```text
.chanset #channel +ytitle
```

### Example

```text
[YouTube] Queen - Another One Bites the Dust (Official Video Remastered) | Uploaded by: Queen Official | Duration: 3:39
```

### Credits

Historical reference: YouTube Title 2.0.5 by BLaCkShaDoW.

FFX YouTube is an independent modern implementation using yt-dlp for metadata retrieval.

**Testing:** Live-tested using a KIRE-hosted Eggdrop. Standard URLs, timestamped URLs, short URLs, Unicode titles and IRC color formatting were verified.

**License:** MIT for the FFX implementation.

[Source code and documentation](./Entertainment/YouTube/)

---

## IRCu Scripts

Authentication utilities designed for IRCu-based network environments.

### XLogin — Standard

**Version:** v2.0.0

Authentication automation for standard IRC service accounts.

[Source code](./IRCu%20Scripts/XLogin/xlogin.tcl)

### XLogin — IRC Operator

**Version:** v2.0.0

Authentication utilities intended for authorized IRC network operators.

[Source code](./IRCu%20Scripts/XLogin/xlogin-ircop.tcl)

**Status:** Testing.

Always configure authentication settings according to your network's requirements.

[Project documentation](./IRCu%20Scripts/XLogin/)

---

## 🚧 FFX Eggdrop Control Center (ECC)

**Development version: v0.3.0-dev.3d**

FFX Eggdrop Control Center is an upcoming mIRC addon designed to provide centralized graphical management of multiple Eggdrop bots.

ECC establishes independent socket connections to Eggdrop Partyline listeners rather than relying on traditional mIRC DCC Chat windows.

### Implemented and Tested Features

- Multiple independent Eggdrop profiles
- Simultaneous Partyline connections
- Independent connection state management
- Event-driven socket processing
- Interactive @ECC console
- Graphical connection controls
- Password entry dialog
- Session-only password management
- Connect / Disconnect / Reconnect
- Connect All / Disconnect All
- Connection diagnostics
- SSH-tunnel-based connectivity testing

### Planned Features

- User Management
- Channel Management
- Ban Management
- Partyline tools
- Additional connection and security controls
- FFX Tcl script integration
- Centralized addon management
- Graphical configuration of supported FFX modules

### Security

Native TLS authentication remains locked pending successful hostname verification.

SSH-tunneled connections have been successfully tested with three independent Eggdrop profiles.

ECC does not currently store Partyline passwords permanently.

**Status:** Active development — not yet publicly released.

*One control center. Multiple bots. Endless possibilities.*

---

## 🔐 Eggdrop Custom Flags

Several FFX projects use native Eggdrop custom permission flags.

| Flag | Purpose |
|---|---|
| +M | Authorized management or AKA access, depending on the project |
| +N | Additional management permissions in supported legacy projects |
| +I | Invitation or restricted-channel access |
| +H | Help Channel Helper exemption |

Global and channel-specific permissions are independent.

Each project defines its own authorization requirements. Always consult its individual documentation before assigning flags.

Only grant privileged flags to trusted and properly identified Eggdrop users.

---

## 🛠️ Installation

Most Tcl projects follow a standard installation procedure.

1. Download the required project.
2. Read its individual README and release notes.
3. Copy the Tcl file into the Eggdrop scripts directory.
4. Configure the script's SETTINGS section.
5. Add the source directive to your Eggdrop configuration.

```tcl
source scripts/YourScript.tcl
```

6. Rehash or restart Eggdrop as instructed by the project.
7. Configure the required user and channel permissions.
8. Enable the module on the appropriate channels.
9. Verify its behavior before deploying it in production.

When replacing a historical script, remove the old source directive and restart Eggdrop to avoid conflicting legacy binds and timers.

---

## ⚙️ Requirements

The modern FFX Eggdrop projects primarily target:

- Eggdrop 1.10.x
- Tcl 8.6 or newer
- Linux or compatible Unix environments
- Standard Eggdrop server, IRC and channels modules

Additional requirements are documented individually.

The mIRC addons target supported Microsoft Windows and mIRC environments.

---

## 🧪 Testing & Compatibility

### Primary Test Networks

- **IRCHistory** — IRCu
- **DALnet** — Bahamut

### Additional Test Network

- **IRC4Fun**

### Testing Environments

- Debian Linux
- KIRE Shell Hosting
- Eggdrop 1.10.2
- Tcl 8.6
- mIRC 7.86
- Windows 11

Development follows a combination of:

- Local Tcl regression testing
- Controlled live IRC testing
- Permission verification
- Multi-channel testing where applicable
- Timer and resource management checks
- Connection recovery testing
- Compatibility testing

Testing coverage varies by project. Refer to each project's README for verified functionality and known limitations.

Compatibility with every IRCd, services implementation or Eggdrop configuration is not guaranteed.

---

## 💡 Development Philosophy

FFX Projects is committed to developing software that respects the original spirit of IRC.

Our development principles include:

- Keep lightweight utilities lightweight.
- Avoid unnecessary dependencies.
- Prefer native Eggdrop functionality.
- Respect operator control.
- Preserve historical developer credits.
- Use clear and maintainable code.
- Provide meaningful documentation.
- Test before releasing.
- Give administrators control over automation.
- Preserve compatibility wherever reasonably possible.

Modernization should improve functionality and reliability without unnecessarily complicating the original concept.

---

## 🛡️ Security & Privacy

When deploying IRC automation tools:

- Never publish passwords, private keys or authentication credentials.
- Restrict administrative permissions to trusted users.
- Avoid permissive or nickname-only authorization masks.
- Use encrypted or securely tunneled connections where appropriate.
- Protect local databases and configuration files.
- Inform users about monitoring and nickname-history retention where applicable.
- Avoid exposing privileged WHOIS information.
- Test automated kick and ban functionality in controlled channels.
- Review interactions between multiple moderation scripts.
- Keep Eggdrop, Tcl and external dependencies updated.

FFX Projects aims to minimize unnecessary collection and storage of user information.

---

## 📄 Release Status

| Status | Meaning |
|---|---|
| Development | Implementation is in progress |
| Testing | Controlled functional testing is underway |
| Alpha | Initial public release with verified core functionality |
| Beta | Broader testing and feature stabilization |
| Stable | Mature release intended for regular use |

Alpha releases may contain limitations or unexpected behavior. Administrators should review the documentation before production deployment.

---

## ⚖️ Licensing & Historical Credits

New independent FFX implementations are generally distributed under the **MIT License**, unless otherwise specified.

Licensing is defined individually for each project.

Historical scripts and modernized legacy projects may retain separate copyright, attribution and distribution conditions.

Modernizing a historical project does not remove the original developer's ownership or contributions.

FFX Projects acknowledges the IRC scripting community and the developers who contributed to the evolution of Eggdrop, mIRC and IRC over the years.

Please preserve applicable copyright and attribution notices when redistributing or modifying these projects.

---

## 🐛 Bug Reports & Suggestions

Bug reports, feature suggestions and compatibility feedback are welcome through the [Issues section](https://github.com/FFXProjects/Eggdrop-TCLs-And-mIRC-Addons/issues) of this repository.

When reporting a problem, please include:

- Project name
- Script version
- Eggdrop version
- Tcl version
- IRC network and IRCd, if known
- Steps to reproduce the issue
- Relevant error messages

Please remove passwords, private hostmasks, personal information and other sensitive data before submitting a report.

---

## 👨‍💻 Developer & Maintainer

**George (aka FireFoX / FiReSToRm)**

Founder of FFX Projects

Independent Developer | IRC Enthusiast | Open Source Contributor

*Born From Fire... Raised On IRC... So I Returned...*

---

## 🌐 Official Websites

- [FFX Projects](https://ffxprojects.site)
- [IRCHistory.eu](https://irchistory.eu)
- [FFX Projects on GitHub](https://github.com/FFXProjects)

---

## ❤️ Keeping IRC Alive

IRC is more than a protocol.

It is a history of communities, friendships, creativity and generations of developers who helped shape online communication.

FFX Projects is our contribution to keeping that history alive.

---

<div align="center">

### FFX PROJECTS | IRCHISTORY.EU

**Connecting to IRC...**

**Connection Established... Welcome Back...**

© 2026 FFX Projects

</div>
