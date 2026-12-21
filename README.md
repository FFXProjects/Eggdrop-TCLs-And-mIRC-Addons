# FFX Eggdrop TCLs & mIRC Addons

**FFX Projects | IRCHistory.eu**

*Preserving the past, building the future.*

A collection of original and carefully modernized Tcl scripts for Eggdrop IRC bots and mIRC addons, developed and maintained by **George (aka FireFoX)** under FFX Projects.

The repository brings together tools for IRC channel management, authentication, user association and network operations. Our goal is to preserve useful IRC-era projects while creating reliable, maintainable tools for today's IRC networks.

## Projects

### Channel Management

| Project | Version | Testing / Release Status | License / Distribution |
| --- | --- | --- | --- |
| [FFX AutoLimit System](./Channel%20Management/AutoLimit/) | v0.1.0-alpha | Alpha — live tested | MIT |
| [FFX AKA System](./Channel%20Management/AKA%20System/) | v0.1.0-alpha | Alpha — live tested on DALnet | MIT |
| [FFX AutoInvite](./Channel%20Management/Command%20Channel%20Invite/) | v0.1.0-alpha | Alpha — live tested on DALnet | MIT |
| [FFX KeepOut](./Channel%20Management/KeepOut/) | v0.1.0-alpha | Alpha — live tested on DALnet | MIT |
| [GiveOP & TakeOP](./Channel%20Management/GiveOP/) | v2.0.0 | Live tested | Distribution pending |
| [FFX Ban System — Eggdrop Tcl](./Channel%20Management/Ban%20System/) | v2.0.0 | Live tested; Tcl source distribution pending | Historical rights pending |
| [FFX Ban System — mIRC Addon](./Channel%20Management/Ban%20System/) | v1.0.0 | Basic live integration tested | See project documentation |

### IRCu Scripts

| Project | Version | Status | License |
| --- | --- | --- | --- |
| [XLogin — Standard](./IRCu%20Scripts/xlogin.tcl) | v2.0.0 | Testing | MIT |
| [XLogin — IRC Operator](./IRCu%20Scripts/xlogin-ircop.tcl) | v2.0.0 | Testing | MIT |

---

## FFX AutoLimit System

**Latest release: v0.1.0-alpha — December 20, 2026**

An original, configurable automatic channel limit management system for Eggdrop. The bot adjusts the IRC channel capacity (+l) while respecting configured safeguards, operator decisions, and membership changes.

### Key Features

- Fixed, percentage, and hybrid capacity calculation
- Independent per-channel settings and persistence
- JOIN/PART debounce, periodic checks, cooldown, and hysteresis
- JOIN flood protection and temporary freeze
- Operator protection and manual override/resume
- Keep, remove, or safely restore the existing limit on disable
- Manual primary/standby operation
- IRC and Partyline management commands
- Access control and logging levels
- Conservative mode and synchronization safeguards

**Requirements:** Eggdrop 1.10.x and Tcl 8.6 or newer.

**Test networks:** IRCHistory (IRCu) and DALnet.

**Testing:** Live functional testing and 78/78 mocked Tcl regression checks passed. The release remains Alpha pending broader interoperability and extended-duration testing.

[Source code and full documentation](./Channel%20Management/AutoLimit/)

---

## FFX AKA System

**Latest release: v0.1.0-alpha — December 20, 2026**

An original, lightweight Also Known As (AKA) nickname history system for Eggdrop IRC bots.

FFX AKA records nickname associations observed in explicitly monitored channels and provides authorized users with private nickname lookups.

### Key Features

- Lightweight architecture using native Tcl data structures
- Independent monitoring and query flags per channel
- Account-based matching where reliable account tracking is available
- Exact user@host fallback with clear evidence labels
- Exact nickname searches using the !aka command
- Private NOTICE replies
- Global custom permission flag +M
- Automatic record expiration after 60 days of no observed presence in any monitored channel
- Automatic database persistence
- Independent databases per bot and IRC network
- Single periodic timer
- No external database dependencies
- No raw hostmask or account identifier disclosure in query results

### Example

    !aka Testnick

Example response:

    [FFX AKA] Testnick (possible user@host match): testernick

Nickname associations are based on observed evidence and should not be treated as definitive proof of a user's identity.

**Requirements:** Eggdrop 1.10.x and Tcl 8.6 or newer.

**Live test network:** DALnet.

**Testing:** Live functional testing and 29/29 mocked Tcl regression checks passed. Live account-based matching and IRCu compatibility remain to be verified.

**License:** MIT.

[Source code and full documentation](./Channel%20Management/AKA%20System/)

---

## FFX AutoInvite

**Latest release: v0.1.0-alpha — December 20, 2026**

A simple and lightweight automatic invitation utility for Eggdrop IRC bots.

FFX AutoInvite invites authorized users to a configured destination channel when they join an explicitly enabled source channel.

### Key Features

- Single JOIN event binding
- Independent per-channel activation
- Configurable destination channel
- Configurable local permission flag
- Local +I permission by default
- Automatic IRC invitations
- Private NOTICE notifications
- Destination channel operator verification
- No unnecessary invitations to existing destination members
- No timers
- No databases
- No external dependencies beyond Eggdrop and Tcl

### Example

Enable AutoInvite on a source channel:

    .chanset #YourChannel +ffxautoinvite

Grant the required local permission:

    .chattr YourHandle |+I #YourChannel

Authorized users will receive an invitation to the configured destination when they join the source channel, provided that the bot is present and opped in the destination and the user is not already there.

**Requirements:** Eggdrop 1.10.x and Tcl 8.6 or newer.

**Live test network:** DALnet.

**Testing:** Live functional testing and 11/11 mocked Tcl regression checks passed.

**Historical reference:** Auto Invite Tcl 1.0 by BLaCkShaDoW (BLaCkShaDoW Productions).

**License:** MIT, applicable to the independent FFX implementation.

[Source code and full documentation](./Channel%20Management/Command%20Channel%20Invite/)

---

## FFX KeepOut

**Latest release: v0.1.0-alpha — December 21, 2026**

A lightweight restricted-channel protection utility for Eggdrop IRC bots.

FFX KeepOut protects invite-only (+i) and keyed (+k) channels by removing unauthorized users who enter an explicitly protected channel.

### Key Features

- Independent per-channel activation
- Invite-only (+i) channel protection
- Keyed (+k) channel protection
- Configurable global or local permission flag
- Global or local +I permission by default
- Kick-only mode by default
- Optional temporary channel bans
- Configurable native Eggdrop ban masks
- Automatic ban expiration through Eggdrop
- JOIN and REJN event handling
- Operator status verification
- Compatibility with FFX AutoInvite
- No custom timers
- No separate databases
- No external Tcl libraries

### Example

Grant access to an authorized user:

    .chattr YourHandle |+I #RestrictedChannel

Enable KeepOut:

    .chanset #RestrictedChannel +ffxkeepout

Disable KeepOut:

    .chanset #RestrictedChannel -ffxkeepout

Protection applies only when the channel has +i or +k enabled and the bot holds operator status.

Authorized users must have the configured permission before protection is enabled. Use one enforcing bot per channel.

**Requirements:** Eggdrop 1.10.x and Tcl 8.6 or newer.

**Live test network:** DALnet.

**Testing:** Live tests confirmed unauthorized user removal, authorized access, AutoInvite integration, temporary ban creation and expiration, and keyed-channel removal. All 16/16 mocked Tcl regression checks passed. Actual netsplit return behavior and broader IRCd compatibility remain to be live-tested. See the project README for additional testing observations.

**Historical reference:** keepout.tcl v1.3, originally developed by slennox.

**License:** MIT, applicable to the independent FFX implementation.

[Source code and full documentation](./Channel%20Management/KeepOut/)

---

## GiveOP & TakeOP

Modernized channel operator management utilities for authorized Eggdrop users.

- Version: v2.0.0
- Access: global custom Eggdrop flag +M
- Status: live tested; distribution status pending

[Project documentation](./Channel%20Management/GiveOP/)

---

## FFX Ban System

A modernization of historical Eggdrop ban management scripts, together with a separately versioned mIRC companion addon.

### Key Features

- Global and channel ban management across Eggdrop-managed channels
- Temporary and permanent bans
- Banlist inspection and search
- Permission checks and protection mechanisms
- Companion mIRC controls

**Eggdrop Tcl:** v2.0.0 — live tested; historical source distribution clearance pending.

**mIRC Addon:** v1.0.0 — basic live integration tested.

[Project, documentation and credits](./Channel%20Management/Ban%20System/)

### Historical Attribution

- **Original creator and coder:** rmm (circa 2002)
- **Historical developers and contributors:** Desolator & immortal
- **Revision coder and current maintainer:** George (aka FireFoX)

Historical contributions and distribution rights are respected. Modernization does not establish ownership of historical source code.

---

## XLogin

Authentication utilities for compatible IRCu and GNUWorld service implementations.

- [Standard XLogin](./IRCu%20Scripts/xlogin.tcl)
- [IRC Operator XLogin](./IRCu%20Scripts/xlogin-ircop.tcl)

Both versions are currently identified as v2.0.0 — Testing.

Configure authentication settings carefully and follow the requirements of your IRC network.

---

## Development Philosophy

FFX Projects focuses on creating and maintaining IRC software that balances traditional IRC functionality with modern development practices.

Our development principles include:

- Lightweight and efficient implementations
- Modular and maintainable code
- Security-conscious design
- User-configurable behavior
- Independent per-channel settings where applicable
- Compatibility with modern Eggdrop versions
- Broad IRC daemon compatibility where possible
- Controlled testing before public releases
- Respect for historical developers and original contributions

We believe that a simple task should have a simple solution. New functionality should not introduce unnecessary complexity or resource consumption.

## Access Control

Scripts use Eggdrop's native user records and permission flags.

Some legacy management scripts use the independent global custom flags +M and +N; follow each individual project's documentation when assigning permissions.

| Project | Access Control |
| --- | --- |
| FFX AutoLimit | Native global/channel owner and master flags; operator read-only access |
| FFX AKA | Configurable global custom flag +M |
| FFX AutoInvite | Configurable local custom flag +I |
| FFX KeepOut | Configurable global or local custom flag +I |
| GiveOP & TakeOP | Global custom flag +M |
| FFX Ban System | See individual project documentation |

Always restrict privileged access to trusted users.

## Official Testing Networks

All active FFX Eggdrop and mIRC addon development uses the following official testing networks:

- **IRCHistory** — IRCu environment
- **DALnet**

| Project | Live Testing | Mocked Regression Tests |
| --- | --- | --- |
| FFX AutoLimit System | IRCHistory and DALnet | 78/78 PASS |
| FFX AKA System | DALnet | 29/29 PASS |
| FFX AutoInvite | DALnet | 11/11 PASS |
| FFX KeepOut | DALnet | 16/16 PASS |
| **Total** | | **134/134 PASS** |

Older utilities retain their network-specific requirements and testing status.

Compatibility with every IRC daemon, service implementation, or Eggdrop configuration is not guaranteed. Test each script on channels that you administer before using it in production.

## Installation

1. Open the desired project directory.
2. Read its individual README, requirements, license, and release notes.
3. Copy the appropriate Tcl file to your Eggdrop scripts directory.
4. Configure the script and add its source line to your Eggdrop configuration.
5. Rehash or restart the bot as instructed by the project.
6. Verify permissions, settings, and behavior in a controlled environment.

For mIRC addons, follow the installation instructions provided within each individual project.

Never publish actual credentials, passwords, private keys, private databases, or sensitive configuration values.

## Licensing

Licensing is defined **per project**. Do not assume that one license applies to every file in this repository.

- FFX AutoLimit System: MIT License.
- FFX AKA System: MIT License.
- FFX AutoInvite: MIT License, applicable to the independent FFX implementation.
- FFX KeepOut: MIT License, applicable to the independent FFX implementation.
- XLogin utilities: MIT License.
- Historical or modernized legacy projects: see their individual copyright, credits, and distribution notices.

Where distribution clearance is pending, the relevant testing status does not represent permission to redistribute historical code.

## Feedback and Bug Reports

Bug reports, compatibility feedback, and feature suggestions are welcome through [GitHub Issues](https://github.com/FFXProjects/Eggdrop-TCLs-And-mIRC-Addons/issues).

Please include:

- Project name and version
- Eggdrop, Tcl or mIRC version, as applicable
- IRC network and daemon, where known
- Reproduction steps
- Relevant error messages

Remove any sensitive information before posting.

## Maintainer

**George (aka FireFoX)**

Independent Developer & IRC Enthusiast  
Founder of FFX Projects

## Official Websites

- [FFX Projects](https://ffxprojects.site)
- [IRCHistory.eu](https://irchistory.eu)
- [FFX Projects on GitHub](https://github.com/FFXProjects)

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Where it all begun... IRC is still here.*
