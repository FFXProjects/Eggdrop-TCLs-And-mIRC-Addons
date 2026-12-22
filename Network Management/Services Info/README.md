# FFX Services Info — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A lightweight Eggdrop Tcl script for querying IRC registration services with
one command. Automatically detects the service family and returns selected
registration information as private NOTICEs.

> First public alpha. Live-tested on IRCHistory (GNUWorld/CService) and
> DALnet. Other service families require further live testing and verified
> service identities before enabling INFO queries.

## Features

- `!info Nickname`, `!info Username` (GNUWorld), and `!info #channel`.
- Automatic service discovery using VERSION and WHOIS.
- GNUWorld/CService INFO and CHANINFO support.
- NickServ/ChanServ INFO support, including DALnet full service addressing.
- Automatic recognition of unavailable and unsupported services.
- Global-owner notes and a configurable command-channel alert on detection failure.
- Channel-specific opt-in and private English-language NOTICEs.
- Recognition of unregistered targets, INVISIBLE, LANG, and non-expiring nicknames.
- One active request per bot, cooldown, bounded reply collection, and timeout.
- No database, external executable, service credentials, or extra Tcl package.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop server, IRC and channels modules; notes support for owner notes.
- A configured channel and Eggdrop channel file for persistent channel flags.
- An ordinary IRC client connection with access to registration INFO commands.
  GNUWorld deployments may require the bot to authenticate with X using a
  normal, non-privileged service account before INFO is available.

## Installation

1. Copy the Tcl file to the bot's scripts/ directory.
2. Set `command_channel` to your own command channel.
3. Review `trusted_hosts` and confirm each service identity for your network.
   The observed IRCHistory and DALnet identities are already included.
4. Remove any older source directive for this script and add:

   ```tcl
   source scripts/FFX-Services-Info-v0.1.0-alpha.tcl
   ```

5. Rehash or restart the bot. Detection begins on IRC connection or first
   load while connected. Use the owner status command to check completion.
6. Enable the script only on the desired channels:

   ```text
   .chanset #YourChannel +ffxinfo
   ```

Disable with:

```text
.chanset #YourChannel -ffxinfo
```

Use the normal Eggdrop save command to persist your channel configuration.

## Usage

```text
!info ExampleNick
!info #ExampleChannel
```

On GNUWorld/CService, users must provide the X account username, which
does not necessarily match their current IRC nickname:

```text
!info ExampleAccount
```

### Partyline commands

Global owners only:

| Command | Purpose |
|---|---|
| `.ffxinfostatus` | Display detection state, mode, software, service identities, pending alerts, and active request |
| `.ffxinfodetect` | Start detection again without restarting the bot |

### Example replies

```text
[FFX Info] Information about: ExampleAccount - Unable to view user details (Invisible)
[FFX Info] Flags: INVISIBLE | Language: EN
```

For a registered channel, for example:

```text
[FFX Info] #ExampleChannel is registered by:
[FFX Info] Founder: ExampleFounder
[FFX Info] Last seen: 0 days, 01:23:45 ago
```

Typical negative replies are:

```text
[FFX Info] Channel #ExampleChannel is not registered or not found.
[FFX Info] Nickname ExampleNick is not registered or not found.
[FFX Info] Username ExampleAccount is not registered or it is an IRC Nickname instead of X Username.
```

## Automatic detection

The bot sends `VERSION services*`, then WHOIS queries for X, NickServ and
ChanServ. If appropriate, it queries the exact services server reported by
WHOIS numeric 312. Software recognition includes GNUWorld, DALnet Services,
Anope, Atheme and Xtheme.

| Detection result | Action |
|---|---|
| NickServ and ChanServ found | SERVICES mode |
| NickServ and ChanServ explicitly absent; X found | CSERVICE mode |
| All three explicitly absent | UNSUPPORTED; HALT ALL |
| Inconclusive or partial detection | UNKNOWN; HALT ALL |

A missing VERSION response does not itself prevent classification.
An inconclusive WHOIS is not treated as an explicit negative response.
The known GNUWorld X realname hint is displayed in Partyline status.

The HALT ALL state stops this addon, not the bot or other scripts. It logs
the cause and attempts to send a note to each global +n owner. It also
announces the result in the configured command channel, immediately if
present or after the bot joins. Notifications are limited to one alert
cycle per IRC connection. Redetection is available to owners.

### Request routing

| Service family | User lookup | Channel lookup |
|---|---|---|
| GNUWorld/CService | `PRIVMSG X :INFO Username` | `PRIVMSG X :CHANINFO #channel` |
| DALnet Services | `PRIVMSG NickServ@services.dal.net :INFO Nickname` | `PRIVMSG ChanServ@services.dal.net :INFO #channel` |
| Other detected NickServ/ChanServ services | `PRIVMSG NickServ :INFO Nickname` | `PRIVMSG ChanServ :INFO #channel` |

DALnet full addressing is selected by recognized VERSION software or the
known services.dal.net server from numeric 312. Other service formats
remain subject to validation.

## Settings

All settings are inside the `::ffxinfo` namespace.

| Setting | Default | Description |
|---|---|---|
| command_channel | #YourCommandChannel | Owner alert channel; configure before use |
| startup_delay | 10 | Initial detection delay (seconds) |
| timeout | 12 | Per-probe detection timeout (seconds) |
| gap | 2 | Detection probe spacing (seconds) |
| trusted_hosts | Observed IRCHistory and DALnet identities | Exact service user@host allowlist |
| include_addresses | 0 | Include supported public service address fields when set to 1 |
| info_timeout | 20 | Maximum INFO collection time (seconds) |
| info_quiet | 3 | Quiet completion interval for GNUWorld (seconds) |
| info_cooldown | 5 | Request cooldown (seconds) |
| info_limit | 16 | Maximum distinct collected output lines |
| info_logo | Bold orange [FFX Info] | IRC NOTICE prefix |

For other networks, update the exact entries in `trusted_hosts` after
confirming the real services identities with that network's administrator.
The default settings are deliberately restricted to observed identities.
Never add unrestricted or wildcard service host masks.

On networks where Eggdrop's own message flood controls ignore a verified
service, configure an exact hostmask with the global Friend (+f) flag if
appropriate for your bot, and remove any existing matching ignore. Do not
grant service handles administrative privileges or disable flood control
globally. This script does not change the Eggdrop userfile or ignore list.

## Privacy and limitations

INFO results are routed to the original requester by NOTICE only. The
request must come from an enabled channel, and the requester must still
have the same observed user@host in that channel before a reply is queued.
NOTICE is private routing, not end-to-end encryption.

The script accepts service replies only from an exact configured identity
that matches discovery, with matching service nickname, recipient and
request target where available. Hostmask-based trust is not cryptographic
authentication. Use an ordinary, non-privileged account; service operators
may receive additional private information not suitable for relay.

Recognized fields are explicitly selected; raw service output is never
forwarded or evaluated as Tcl. Email addresses, passwords, memos, channel
key parameters, and unrecognized fields are not relayed. Optional observed
Last seen address and Founder address fields are off by default.

GNUWorld public account output is currently limited to the information
header and recognized INVISIBLE/LANG flags; additional visible account
fields have not been verified. Incomplete or unrecognized output may
produce a timeout rather than a partial result. DALnet replies are
collected through the observed end-of-info marker; GNUWorld uses a bounded
quiet interval. Non-DALnet NickServ/ChanServ output formats may need
additional parsers.

Traditional IRC service notices do not carry request IDs. Avoid independent
INFO commands to the same service from the bot during an active request.
Rapid or concurrent requests while busy or on cooldown are ignored, rather
than redirected to another requester. Queued notices cannot be recalled.

## Test status

Live testing of the development builds confirmed:

- IRCHistory: CService mode, INFO on an invisible account, INVISIBLE/LANG,
  CHANINFO on a registered channel, and unknown username/channel feedback.
- DALnet: Services detection, VERSION software recognition, full service
  addressing, registered nickname/channel lookups, non-expiring nickname
  notice, and unknown nickname/channel feedback.
- Private NOTICE routing and the final differentiated error messages on
  both networks.

All **94 mocked Tcl regression assertions** passed. These also cover
detection failures and owner alerts, missing VERSION responses, request
correlation, untrusted notices, private-field filtering, cooldown,
timeouts and cleanup. HALT ALL alert delivery and other service families
have not been live-tested.

The alpha package changes only the version label of the tested dev.2d
script. To run the included regression tests:

```sh
tclsh tests/regression.tcl
```

## Credits and license

Original FFX implementation by **George (aka FireFoX)**.

Released under the MIT license. See LICENSE.

[FFX Projects](https://ffxprojects.site) |
[IRCHistory.eu](https://irchistory.eu) |
[GitHub](https://github.com/FFXProjects)
