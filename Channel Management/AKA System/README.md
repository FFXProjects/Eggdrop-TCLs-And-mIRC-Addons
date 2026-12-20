# FFX AKA System — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — original Eggdrop Tcl project by FireFoX.

A lightweight, opt-in **Also Known As (AKA)** nickname-history utility for IRC channel management. It associates nicknames observed in explicitly monitored channels and provides authorized, private NOTICE lookups.

> Alpha release: use only on channels you administer and inform users about monitoring and retention. Results describe observed associations, not proof that two nicknames belong to the same person.

## Features

- Independent monitoring and query flags per channel.
- Exact nickname searches via `!aka`; results delivered privately by NOTICE.
- A configurable global Eggdrop access flag (default: custom uppercase `+M`).
- Account-based associations when the necessary IRCv3 capabilities and WHOX tracking are available; otherwise exact user@host evidence.
- A separate database per bot/network, shared across that bot's monitored channels.
- Records expire after 60 days of no observed presence in any monitored channel, not 60 days of inactivity.
- One repeating five-minute timer for presence refresh, expiration and dirty-only storage.
- Native Tcl data structures and atomic file replacement; no external database or dependencies beyond Eggdrop/Tcl.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop server, IRC and channels modules.
- Configured channels and Eggdrop user records for authorized query users.
- A writable private data directory; a configured Eggdrop channel file to persist channel settings.

## Installation

1. Copy `FFX-AKA-v0.1.0-alpha.tcl` into the bot's scripts/ directory.
2. Remove or comment out source lines for previous AKA versions. Add:

       source scripts/FFX-AKA-v0.1.0-alpha.tcl

3. Rehash or restart Eggdrop. The periodic presence scan runs within five minutes; newly observed JOIN and NICK events are processed immediately. Both channel flags are disabled by default on new configurations.
4. Choose the channels that may be monitored and the channels that may host lookup commands. For example, on the partyline:

       .chanset #ChatRoom +ffxaka
       .chanset #BotCommands +ffxakaquery
       .chattr YourHandle +M

   Replace the example channel names and handle with actual Eggdrop records. Assign the uppercase global custom flag M only to trusted users. Save channel/user settings with the bot's native persistence commands (e.g. .chansave and .save).

## Channel flags

| Flag | Default | Description |
| --- | --- | --- |
| +ffxaka | OFF | Record nickname evidence and observed presence in this channel |
| +ffxakaquery | OFF | Allow authorized users to issue `!aka` in this channel |

The flags are independent. A monitored channel need not permit queries. A command-only channel need not collect nickname history. Both flags can be enabled in the same channel when appropriate.

Disable monitoring and/or queries using the corresponding negative flags:

    .chanset #ChatRoom -ffxaka
    .chanset #BotCommands -ffxakaquery

Disabling monitoring stops new observations from that channel; it does not immediately delete historical records. Disabling queries does not erase the database.

## Usage

From a channel with +ffxakaquery, an authorized user enters:

    !aka Testnick

Example private NOTICE:

    [FFX AKA] Testnick (possible user@host match): testernick

Example when no matching record exists:

    [FFX AKA] No records found for UnknownNick. Previous records may have expired after 60 days of no observed presence in any monitored channel.

Nicknames are matched exactly, using the network's IRC case mapping when available. Wildcard searches are not supported. Unauthorized queries, or queries in a channel without +ffxakaquery, are ignored. Queries may return associations observed in any of the bot's monitored channels on that network.

If the nickname occurs under multiple independent identity keys, matching records are shown separately and are not merged merely because they share a nickname. Up to three matching groups are displayed by default.

## Identity matching

The script checks negotiated extended-join and account-notify capabilities, WHOX availability and whether Eggdrop's WHOX implementation is enabled. When those checks pass and a known services account is available, the record is keyed by account.

Otherwise, the script uses an exact user@host association (case-insensitive host, exact ident including any tilde). It does not merge users merely because they share a host or IP. An account match is evidence of a shared account; a possible user@host match is weaker evidence and may be affected by reused or changing hosts, ident values and shared systems. Do not use AKA results alone as a basis for moderation actions.

The script avoids Eggdrop 1.10.2's potentially unsafe accounttracking Tcl command. If the required capabilities are unavailable, it falls back to user@host without requesting or enabling new IRC capabilities.

## Settings

Edit the SETTINGS block at the beginning of the Tcl file.

| Setting | Default | Description |
| --- | --- | --- |
| access_flag | M | Global Eggdrop custom permission flag |
| retention_days | 60 | Days without observed presence before expiration |
| interval | 300 | Periodic refresh and dirty-save interval, in seconds |
| max_aliases | 20 | Maximum retained nicknames per identity; oldest recorded aliases are trimmed |
| max_identities | 10000 | Maximum identity records; new identities are skipped at capacity |
| max_results | 3 | Maximum matching identity groups displayed per query |
| network_id | empty (automatic) | Stable, unique network label; automatic IRC NETWORK or configured Eggdrop network |
| database_id | empty (automatic) | Stable bot ID; automatic configured botnet nickname or configured nick |
| data_dir | ffxaka-data in the bot working directory | Dedicated local database directory |

Use separate database IDs for distinct bots. Do not run multiple instances against the same database file. If automatic network/bot identification is unavailable, configure the corresponding ID. Do not reuse a manually assigned network_id across different networks for the same database ID. Changing an ID selects a different database. Restart after changing database identity or storage settings.

## Retention and storage

All nicknames associated with a record remain associated while the identity continues to be observed in any monitored channel, subject to the alias limit. A stationary user is refreshed by periodic channel-list scans even without chat activity. Users shown as netsplit are skipped by the periodic scan.

Retention is based on the last **observed** presence, not a guarantee of actual presence while the bot is disconnected. Expired records are removed on a database load, periodic scan or authorized lookup, and changes are written during the next dirty save. Expiration can therefore be delayed while the bot is offline.

Files are stored as Tcl data, not executable scripts. Each database filename encodes the bot and network IDs. A corrupt or mismatched database is not overwritten; the script blocks access for that connection until the issue is resolved. Data changes are saved periodically and on supported bot lifecycle events. No SQLite or other database server is required.

**Privacy:** the local database contains account names or user@host identifiers and nickname history in plaintext. It is not encrypted. On Unix, the script uses a private data directory (0700) and database files (0600). Raw account identifiers and hostmasks are not included in query responses. Keep the directory out of public web roots, Git repositories and public backups; restrict access, set appropriate retention and follow your network's data handling rules. Avoid posting real databases or hostmasks in bug reports.

## Compatibility and test status

Live functional testing was completed on **DALnet**, Eggdrop 1.10.2, Tcl 8.6.16:

- Stable operation after replacing the problematic accounttracking call and removing synchronous got-chanlist scanning.
- Nickname association and reverse lookup using user@host fallback.
- Unknown nickname response and retention wording.
- Independent monitoring/query flags, including command-only channel isolation.
- Global +M authorization enforcement.
- Periodic database creation and private file permissions.
- Recovery of stored nickname history after a full bot restart.

Mocked Tcl regression checks include account capability combinations, IRC case mapping, retention, stationary presence refresh, alias and identity limits, independent networks, corrupt database handling, save/reload and timer deduplication.

The account-based path and other IRCds, including IRCu/IRCHistory, have not been live-verified for this release. The implementation uses native Eggdrop interfaces rather than network-specific services commands; broader compatibility remains a goal, not a guarantee.

## Upgrading from development builds

The v0.1.0-alpha Tcl file is the tested dev.2 implementation with its version label changed. Database schema and settings are unchanged. Remove the old source line; retain the data directory and identifiers if you want to keep existing history. Back up the private database before upgrading.

## License and credits

MIT License. See LICENSE.

Developed and maintained by **George (aka FireFoX)**, FFX Projects / IRCHistory.eu.

Historical reference: Ford_Lawnmower's AKA script was reviewed as a reference for the IRC utility concept. FFX AKA is a separate, independently written implementation.

## Feedback

Please include the project version, Eggdrop/Tcl versions, IRCd or network (if known), reproduction steps, and relevant sanitized error messages.

[FFX Projects on GitHub](https://github.com/FFXProjects) · [FFX Projects](https://ffxprojects.site) · [IRCHistory.eu](https://irchistory.eu)
