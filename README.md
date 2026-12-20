# FFX Eggdrop TCLs

**FFX Projects | IRCHistory.eu**

*Preserving the past, building the future.*

A collection of original and carefully modernized Tcl scripts for Eggdrop IRC bots, developed and maintained by **George (aka FireFoX)** under FFX Projects.

The repository brings together tools for IRC channel management, authentication, and network operations. Our goal is to preserve useful IRC-era projects while creating reliable, maintainable tools for today's IRC networks.

---

## Projects

### Channel Management

| Project | Version | Testing / Release Status | License / Distribution |
| --- | --- | --- | --- |
| [FFX AutoLimit System](./Channel-Management/AutoLimit/) | v0.1.0-alpha | Alpha — Live Tested | MIT |
| [GiveOP & TakeOP](./Channel-Management/GiveOP/) | v2.0.0 | Live Tested | Distribution Pending |
| [FFX Ban System — Eggdrop Tcl](./Channel-Management/Ban-System/) | v2.0.0 | Live Tested | Historical Rights Pending |
| [FFX Ban System — mIRC Addon](./Channel-Management/Ban-System/) | v1.0.0 | Basic Live Integration Tested | See Project Documentation |

### IRCu / Undernet Authentication

| Project | Version | Status | License |
| --- | --- | --- | --- |
| [XLogin — Standard](./IRCu-Undernet/xlogin.tcl) | v2.0.0 | Testing | MIT |
| [XLogin — IRC Operator](./IRCu-Undernet/xlogin-ircop.tcl) | v2.0.0 | Testing | MIT |

---

## FFX AutoLimit System

**Latest Release: v0.1.0-alpha — December 20, 2026**

An original, configurable automatic channel limit management system for Eggdrop. The bot adjusts the IRC channel capacity (+l) while respecting configured safeguards, operator decisions, and membership changes.

### Key Features

- Fixed, Percentage and Hybrid limit calculation
- Independent per-channel settings and persistence
- Periodic checks, JOIN/PART debounce and cooldown
- Configurable hysteresis
- JOIN flood protection and temporary freeze
- Operator protection and automatic recovery
- Manual override and explicit resume
- Keep, Remove and Restore policies
- Primary / Standby operation
- IRC and Partyline management commands
- Access control and logging levels
- Channel synchronization and mode safety mechanisms

### Release Information

| Property | Details |
| --- | --- |
| Version | v0.1.0-alpha |
| Release Date | December 20, 2026 |
| Requirements | Eggdrop 1.10.x / Tcl 8.6+ |
| Test Networks | IRCHistory, DALnet |
| Regression Tests | 78/78 PASS |
| License | MIT |
| Developer | George (aka FireFoX) |

The release remains Alpha pending broader IRCd interoperability and extended-duration testing.

[Source Code and Full Documentation](./Channel-Management/AutoLimit/)

---

## GiveOP & TakeOP

Modernized channel operator management utilities for authorized Eggdrop users.

- Version: v2.0.0
- Access: global custom Eggdrop flag +M
- Status: Live Tested
- Distribution: Pending

[Project Documentation](./Channel-Management/GiveOP/)

---

## FFX Ban System

A modernization of historical Eggdrop ban management scripts, together with a separately versioned mIRC companion addon.

### Key Features

- Global Ban management
- Channel Ban management
- Temporary and permanent bans
- Banlist inspection and search
- Permission checks
- Protection mechanisms
- Companion mIRC graphical controls

### Version Information

| Component | Version | Testing Status |
| --- | --- | --- |
| Eggdrop Tcl | v2.0.0 | Live Tested |
| mIRC Addon | v1.0.0 | Basic Live Integration Tested |

Historical Tcl source distribution clearance remains pending.

[Project, Documentation and Credits](./Channel-Management/Ban-System/)

### Historical Attribution

**Original Creator & Coder:**  
rmm (circa 2002)

**Historical Developers & Contributors:**  
Desolator & immortal

**Revision Coder & Current Maintainer:**  
George (aka FireFoX)

Historical contributions and distribution rights are respected. Modernization does not establish ownership of historical source code.

---

## XLogin

Authentication utilities for IRCu / Undernet services.

### XLogin — Standard

- Version: v2.0.0
- Status: Testing
- License: MIT

[Source Code](./IRCu-Undernet/xlogin.tcl)

### XLogin — IRC Operator

- Version: v2.0.0
- Status: Testing
- License: MIT

[Source Code](./IRCu-Undernet/xlogin-ircop.tcl)

Configure authentication settings carefully and follow the requirements of your IRC network.

---

## Access Control

Scripts use Eggdrop's native user records and permission flags.

Some legacy management scripts use the independent global custom flags +M and +N. Follow each individual project's documentation when assigning permissions.

FFX AutoLimit uses native global and channel owner/master flags for write access, with channel operators receiving read-only access.

Always restrict privileged access to trusted users.

---

## Compatibility and Testing

The primary test networks for active FFX Eggdrop development are:

- **IRCHistory — IRCu**
- **DALnet**

Older utilities retain their network-specific requirements and testing status.

Compatibility with every IRC daemon, service implementation, or Eggdrop configuration is not guaranteed.

Test each script on channels that you administer before using it in production.

---

## Installation

1. Open the desired project directory.
2. Read its individual README, requirements, license and release notes.
3. Copy the appropriate Tcl file to your Eggdrop scripts directory.
4. Configure the script and add its source line to your Eggdrop configuration.
5. Rehash or restart the bot as instructed by the project.
6. Verify permissions, settings and behavior in a controlled environment.

Never publish actual credentials, passwords, private keys or sensitive configuration values.

---

## Licensing

Licensing is defined **per project**. Do not assume that one license applies to every file in this repository.

- **FFX AutoLimit System:** MIT License
- **XLogin Utilities:** MIT License
- **Historical and modernized legacy projects:** See their individual copyright, credits and distribution notices.

Where distribution clearance is pending, the relevant testing status does not represent permission to redistribute historical code.

All applicable rights remain with their respective copyright holders.

---

## Feedback and Bug Reports

Bug reports, compatibility feedback and feature suggestions are welcome through [GitHub Issues](https://github.com/FFXProjects/Eggdrop-TCLs/issues).

Please include:

- Project name and version
- Eggdrop and Tcl versions
- IRC network and daemon, where known
- Reproduction steps
- Relevant error messages

Remove any sensitive information before posting.

---

## Developer & Maintainer

**George (aka FireFoX)**

Independent Developer & IRC Enthusiast

Founder of FFX Projects

---

## Official Websites

- [FFX Projects](https://ffxprojects.site)
- [IRCHistory.eu](https://irchistory.eu)
- [FFX Projects — GitHub Profile](https://github.com/FFXProjects)
- [Eggdrop-TCLs — GitHub Repository](https://github.com/FFXProjects/Eggdrop-TCLs)

---

**FFX PROJECTS | IRCHISTORY.EU — 2026**

*Preserving the past, building the future.*

*Where it all begun... IRC is still here.*
