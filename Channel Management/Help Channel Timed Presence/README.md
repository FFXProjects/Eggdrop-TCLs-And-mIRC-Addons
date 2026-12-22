# FFX Channel TimeLimit — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — Help channel session and capacity management for Eggdrop.

A lightweight, opt-in Tcl script for one IRC help channel. Visitors have a fixed
time to receive assistance. Voice suspends their countdown; removing voice
starts a new grace period. Recognized helpers are exempt.

> Alpha release: use in a controlled help channel with an operator available.
> The script can set actual channel bans and kick visitors when enabled.

## Features

- Initial visit: 20 minutes.
- Automatic cancellation when a visitor receives +v.
- Fresh 10-minute grace period when voice is removed.
- Helper exemption through global or channel flag +H.
- Private welcome, return, warning and expiration notices.
- Returning visitors retain their original deadline for the same user@host.
- Temporary 20-minute channel bans, even if a visitor leaves before expiry.
- Operator-loss alerts and deferred enforcement until the bot regains +o.
- One repeating five-second scheduler; at most three expiries processed per scan.
- No external dependencies, database or extra ban-removal timers.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6.
- Eggdrop server, IRC and channels modules.
- One configured help channel.
- An opped bot for enforcement. Use only one enforcing instance per channel.
- A configured Eggdrop channel file if channel settings should persist.

## Installation

1. If migrating from an older time-limit script, remove its `source` line from
   the bot configuration. Do not run both scripts together.
2. Copy `FFX-Channel-TimeLimit-v0.1.0-alpha.tcl` into the bot's `scripts/` directory.
3. Edit its SETTINGS section and replace `#YourHelpChannel` with the actual help channel.
   Confirm that the kick reason and timing values suit the channel.
4. Add the following to the Eggdrop configuration:

   ```tcl
   source scripts/FFX-Channel-TimeLimit-v0.1.0-alpha.tcl
   ```

5. Rehash for a clean installation. When replacing an older script, restart
   the bot to ensure old Tcl binds and timers have been removed.
6. On the Partyline, enable the script for your configured help channel:

   ```text
   .chanset #YourHelpChannel +ffxtimelimit
   .ffxtimelimitstatus
   ```

Replace `#YourHelpChannel` in all examples with your own channel. The flag is
off by default for newly configured channels. A previously enabled channel may
retain its flag across rehashes or restarts.

## Settings

| Variable | Default | Description |
|---|---|---|
| help_channel | #YourHelpChannel | The one monitored channel |
| join_seconds | 1200 | Initial visit allowance |
| post_voice_seconds | 600 | Grace period after -v |
| warning_seconds | 300 | Warning threshold |
| ban_minutes | 20 | Temporary ban duration (1–1440 minutes) |
| helper_flag | H | Custom uppercase helper flag |
| kick_reason | Your time in $help_channel has expired. | Channel-specific reason |
| logging | 1 | Script event logging (0 or 1) |

If a session is shorter than or equal to the warning threshold, the initial
notice already announces the duration and a separate warning is suppressed.
Warnings are sent only to users currently visible in the channel.

## Helper management

Assign a global helper flag or a local helper flag:

```text
.chattr Handle +H
.chattr Handle |+H #YourHelpChannel
```

Use one or the other as appropriate. Grant flags only to trusted, correctly
identified Eggdrop user records. Avoid permissive nickname-only hostmasks.

If you also want Eggdrop's own autovoice behavior, configure its user/channel
flags and settings separately (for example, global +gv on a helper).
The TimeLimit script itself does not grant voice. Helpers are exempt even if
they are not voiced. Channel operators and owners are not implicitly exempt:
assign the helper flag to staff who need permanent access.

## Partyline commands

| Command | Purpose |
|---|---|
| .ffxtimelimitstatus | Display version, enable state, op status and session counts |
| .ffxtimelimitstatus Nickname | Show a visible visitor's countdown, if any |
| .chanset #YourHelpChannel +ffxtimelimit | Enable enforcement |
| .chanset #YourHelpChannel -ffxtimelimit | Disable enforcement |

The status command is restricted to global owners (+n). Disabling clears
tracked sessions on the next scheduler pass; it does not remove existing
native Eggdrop bans.

## Session behavior

- A non-exempt visitor's first join starts the initial countdown.
- PART/QUIT does not reset or pause the deadline. The ban can still be placed
  when the visitor is absent.
- Nickname changes do not reset the countdown if user@host is unchanged.
- +v cancels the existing countdown; -v starts the grace period for
  non-helpers. Revoicing cancels that grace period.
- At expiry, the bot requests a native temporary sticky channel ban with
  the exact observed `*!user@host` mask and kicks a matching present visitor.
- On actual operator loss, the bot sends a public alert and a private
  message to each visible recognized global owner it can resolve.
  Expired sessions remain pending and are rechecked when +o is restored.

## Safety and limitations

- Session identity is based on the observed user@host, not a verified IRC
  account. Reconnecting with a changed user@host may create a new session.
  Shared user@host values may affect more than one visitor. Ambiguous
  simultaneous exact matches are skipped rather than enforced.
- The script does not overwrite existing exact channel bans.
- Native sticky bans remain under Eggdrop's control. Removing only the IRC
  mode may allow Eggdrop to reapply a stored ban. To remove an FFX-created
  ban early, inspect and remove the corresponding native Eggdrop channel
  ban record, not unrelated bans.
- Ban duration is nominal: native expiration checks and IRC mode queues
  can delay the visible unban. In the DALnet test, a one-minute ban was
  visibly removed about two minutes after placement.
- Session data is held in memory. Restarting the bot, leaving the help
  channel or disabling enforcement discards pending session tracking.
  Existing native bans are not removed. Members already present at
  activation do not automatically receive an initial session.
- Do not use competing access-control or ban scripts without reviewing
  their interactions. Review the channel's existing bans and access rules.

## Testing

The dev.1a implementation was live-tested on DALnet using Eggdrop 1.10.2,
with reduced durations (60-second initial, 30-second grace, 15-second warning
and one-minute ban). Observed live results include initial notice/countdown,
voice/devoice, warning, kick/ban, native unban, return without resetting
the deadline, deop alerts, expired-pending state, operator recovery, and
a global Helper exemption following devoice.

The release retains the tested implementation with the alpha version label
and regular deployment defaults. The separate mocked Tcl regression suite
covers 45 assertions, including local and global helper flags, absent
visitor expiry, nickname changes, duplicate masks, existing bans,
scheduler uniqueness, rehash and invalid settings. Mocked cases are not
a substitute for live tests on every IRCd.

Run the included tests using:

```sh
tclsh tests/regression.tcl
```

Additional live testing on other IRCds is welcome. Universal IRCd
compatibility has not been established.

## Credits and license

The original time-on-channel limiter was developed in 2012 by **jack3**,
with requirements and contributions from **George (cr0ntab)**.

Historical reference: http://forum.egghelp.org/viewtopic.php?p=100073#100073

Modernized in 2026 by **George (FireFoX)** for FFX Projects, with the original
author's general permission as confirmed by George. The new implementation
is released under the MIT License; the historical script retains its own
attribution and rights.

**FFX Projects** — https://github.com/FFXProjects  
**IRCHistory.eu** — https://irchistory.eu
