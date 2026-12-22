# FFX Whois — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A lightweight Eggdrop Tcl utility that lets IRC users request WHOIS information
for a nickname in an enabled channel. Results are delivered to the requesting
user by private NOTICE, with the original WHOIS script's color palette.

## Features

- Simple `!whois Nickname` command.
- Channel-specific opt-in activation.
- Private, colored WHOIS responses with English field labels.
- Support for all thirteen numerics handled by the historical script.
- Humorous public replies when users look up themselves or the bot.
- One active request per bot, a five-second cooldown and a 20-second timeout.
- Correlation with the expected recipient and target nickname.
- No evaluation of server-supplied text as Tcl code.
- No database, external libraries or permanent timers.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop server, IRC and channels modules.
- A configured IRC channel.
- A configured Eggdrop channel file if channel settings should persist.

## Installation

1. Copy the Tcl file to the bot's scripts/ directory.
2. Remove or comment out the source directives for older WHOIS scripts.
3. Add the following line to the bot configuration:

   ```tcl
   source scripts/FFX-Whois-v0.1.0-alpha.tcl
   ```

4. Restart Eggdrop when replacing a different WHOIS implementation, so old
   binds do not remain active. Rehash is sufficient when upgrading the FFX
   implementation.
5. Enable the script on your chosen channel:

   ```text
   .chanset #YourChannel +whois
   ```

To disable it:

```text
.chanset #YourChannel -whois
```

The existing +whois flag is intentionally retained for compatibility with the
original activation convention. Previously enabled channels may retain the
flag. Enable it only in channels where WHOIS lookups are appropriate.

## Usage

```text
!whois Nickname
```

A lookup may produce notices like these, depending on the IRCd and the
target's visibility:

```text
[Whois] Host: ExampleNick (ident@example.invalid) Realname: Example User
[Whois] Channels: #chat @#help
[Whois] Server: irc.example.invalid
[Whois] Services: Registered Nick
```

The original logo and label/value colors are preserved. Incoming formatting
and control characters in server-provided values are stripped before output.

### Special responses

If a user looks up their own nickname, the bot replies publicly in the channel:

> Hmmm Nickname why are you trying to /whois yourself? Need reassurance? :P

If a user looks up the current bot nickname:

> Hmmm Nickname i am right here you know! Try /whois BotNick you may be surprised!!!

The actual user and bot nicknames are substituted automatically. Neither
special response sends a server WHOIS command. Both share the cooldown.

## Supported numerics

| Numeric | Output / Action |
|---|---|
| 311 | Host, ident and realname |
| 312 | Server |
| 319 | Channels |
| 317 | Connection and idle time |
| 313 | Operator information (Note) |
| 310 | Additional information (Note) |
| 335 | Bot information (Note) |
| 301 | Away message |
| 671 | Secure connection information (Note) |
| 320 | Additional information (Note) |
| 401 | No such nickname/channel (Note) |
| 307 | Registered Nick |
| 318 | End of WHOIS; release request state |

Numeric availability depends on the IRC daemon, the target user and the
bot's visibility. The script does not request additional WHOIS privileges.
Connection and idle time, for example, will only appear if the IRC server
returns numeric 317. The original single-target WHOIS command is retained.

## Settings

| Setting | Default | Description |
|---|---|---|
| logo | Original WHOIS logo formatting | IRC color and bold prefix |
| tagf | Original bold label formatting | Field label appearance |
| textf | Original red value formatting | Field value appearance |
| timeout | 20 | Request timeout in seconds |
| cooldown | 5 | Minimum delay after a request completes or a special response |

There is no configurable public/private mode: WHOIS data is always sent by
NOTICE, while the two special replies are public channel messages.

Only one request is handled at a time. Commands issued while busy or during
cooldown, and invalid or multi-target input, are ignored. Timeouts are logged
locally. Long WHOIS output lines are truncated to fit the IRC wire limit.

## Privacy and limitations

WHOIS results are only sent to the requester, not to the entire channel.
Before enqueuing a private reply, the script checks that the original
requester is still in the enabled channel with the same observed user@host.
It does not send new results to a different nickname or changed user@host.
Queued IRC messages cannot be recalled after they have been enqueued.

IRC NOTICE is private in routing, not end-to-end encrypted. Only use this
script in suitable channels and avoid loading it on an IRC operator bot,
where WHOIS may expose extra privileged information. Network visibility,
account information and shared or changing hostnames are subject to IRCd
behavior.

The traditional WHOIS protocol on which this script relies does not provide
unique request IDs. Matching the recipient and target isolates unrelated
nicknames and this script's own simultaneous requests, but an independent
WHOIS for the same target from another module may still be indistinguishable.
Avoid loading competing WHOIS scripts.

## Test status

Live-tested on DALnet using the dev.2 implementation:

- Public self-WHOIS and bot-WHOIS replies with dynamic nicknames.
- Private NOTICE delivery for a normal WHOIS.
- Host/realname, channels, server and registered-nick responses.
- Unknown nickname response via numeric 401.

All 74 mocked Tcl regression assertions passed. The regression suite also
covers all thirteen numeric handlers, input validation, unsafe server text,
request isolation, timeout cleanup, cooldown, rehash, requester departure
and changed host, and preservation of original colors.

The alpha release changes the dev.2 version label only. Other numerics and
IRCds were not all live-tested. Broader compatibility remains a goal.

To run the included mocked tests:

```sh
tclsh tests/regression.tcl
```

## Credits and license

Historical reference: **whois.tcl by Ford_Lawnmower**.

**George (aka FireFoX)** developed and maintains this independent FFX
implementation. The MIT license covers the new implementation and
documentation, not the historical script.

[FFX Projects](https://ffxprojects.site) |
[IRCHistory.eu](https://irchistory.eu) |
[GitHub](https://github.com/FFXProjects)
