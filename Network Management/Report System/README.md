# FFX Report System — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A lightweight centralized channel report and acknowledgement utility for
Eggdrop. Visitors request staff assistance from a designated help channel,
and authorized staff acknowledge the pending reports from a separate staff
channel.

## Features

- Centralized `!report #channel reason` command.
- Channel-specific report eligibility using the `+chanreport` flag.
- A configurable help channel and staff channel.
- Three reports per target channel in a rolling ten-minute window by default.
- Private submission confirmations.
- Staff-only `!repack #channel` acknowledgement, with one public message
  in the help channel and one NOTICE per recognized reporter.
- Local Eggdrop +o authorization on the staff channel.
- Pending report expiration after 60 minutes by default.
- Self-report feedback and a two-minute mute for non-channel report attempts.
- IRC case-insensitive channel matching and nickname change tracking.
- No database, external packages or automatic disciplinary actions.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer.
- Eggdrop server, IRC and channels modules.
- Two distinct, configured channels: the help channel and staff channel.
- Bot present in both channels.
- A configured channel file for native channel flag persistence.
- Trusted Eggdrop user records for staff.

The bot need not be present in the report target channel, but that channel
must be configured in Eggdrop and have +chanreport enabled.

## Installation

1. Copy the Tcl file to the bot's scripts/ directory.
2. Edit the SETTINGS block and configure the help and staff channels:

   ```tcl
   variable help_channel "#YourHelpChannel"
   variable staff_channel "#YourStaffChannel"
   ```

3. Remove any older source directives for equivalent report scripts. Add:

   ```tcl
   source scripts/FFX-Report-v0.1.0-alpha.tcl
   ```

4. Rehash or restart Eggdrop. When replacing an unrelated legacy script,
   a restart is recommended to remove its old binds.
5. On the partyline, enable each reportable channel:

   ```text
   .chanset #ExampleChannel +chanreport
   ```

6. Assign trusted staff local operator authorization:

   ```text
   .chattr StaffHandle |+o #YourStaffChannel
   ```

7. Save the user and channel settings using the normal Eggdrop persistence
   commands (.save and .chansave).

To stop accepting reports for a particular channel:

```text
.chanset #ExampleChannel -chanreport
```

This disables new reports for that channel. Existing pending reports can
still be acknowledged until they expire.

## Usage

In the designated help channel:

```text
!report #ExampleChannel Excessive flooding
```

The staff channel receives one message for each accepted report:

```text
[FFX Report] Report for #ExampleChannel from ExampleNick: Excessive flooding
```

The requester receives a private NOTICE:

```text
[FFX Report] Your report for #ExampleChannel has been submitted to the staff. Please do not duplicate it.
```

In the staff channel, a recognized user with the local Eggdrop +o flag can
acknowledge all unexpired pending reports for the target:

```text
!repack #ExampleChannel
```

The help channel receives exactly one public acknowledgement:

```text
[FFX Report] Reports regarding #ExampleChannel have been acknowledged by the staff.
```

Each still-recognizable reporter in the help channel receives one NOTICE,
regardless of the number of reports they submitted for that channel.
The staff member also receives a private confirmation containing the
number of reports acknowledged. An acknowledgement confirms receipt,
not resolution. Repeating an acknowledgement with no pending reports
does not send another public announcement.

A transient IRC @ status or only a global Eggdrop +o flag is not sufficient.

## Self-report protection

If a user attempts to report their own nickname, the bot replies:

```text
[FFX Report] hmmm ExampleNick, it seems like you want to report yourself. I get it you are honest but please!
```

For the next 120 seconds, attempts by the same observed user@host to report
non-channel targets are silently ignored. Valid channel reports still pass
through the standard eligibility and rate-limit checks. The cooldown is not
extended by ignored attempts, and changing nickname does not reset it.

A different IRC user@host is considered a different observed identity.
The cooldown is not an IRC ignore or ban and does not affect other commands.

## Settings

| Setting | Default | Description |
| --- | --- | --- |
| help_channel | #YourHelpChannel | Only channel accepting !report |
| staff_channel | #YourStaffChannel | Only channel accepting !repack |
| max_reports | 3 | Maximum accepted reports per target per rolling window |
| report_window | 600 | Rolling window in seconds |
| pending_ttl | 3600 | Pending report lifetime in seconds |
| selfreport_timeout | 120 | Non-channel report mute in seconds after self-report |
| logo | Bold orange [FFX Report] | IRC output prefix |

The rate limit applies to the target channel across all reporters, not to
each individual sender. It is not reset by acknowledgement. Invalid reports
do not consume quota. The capacity reopens as accepted reports age out of
the rolling window.

Pending acknowledgement records and short-lived rate history are kept
separately. A shared periodic cleanup and checks on incoming commands
handle expiration; no per-report timers are created.

## Privacy and limitations

- Reports are forwarded only to the configured staff channel. Keep that
  channel restricted to authorized staff.
- The report includes the reporter's IRC nickname and supplied reason,
  not their raw user@host.
- The observed user@host is retained temporarily in memory for notice
  correlation and self-report cooldown. It is not a verified services account.
- Private acknowledgements are sent only when the original reporter is
  still recognizable in the help channel with the same observed user@host.
  Nick changes observed in that channel are tracked.
- Users who have left, changed host, or cannot be recognized safely may
  miss the private acknowledgement. The public acknowledgement still occurs.
- No records are saved to disk. A bot restart clears all report state.
  A disconnect clears pending reporter records and self-report mutes;
  short-lived channel rate history is retained. A rehash with the same
  help/staff configuration preserves state. Changing those channels clears
  old state.
- Both the help and staff channel must be available to accept or acknowledge
  reports. Use normal Eggdrop queues and restrict reportable channels to
  the scope actually administered by your staff.
- No kicks, bans or global IRC ignore entries are created by this addon.
  The per-target rate limit is not a universal flood defence.
- NOTICE is private in routing, not end-to-end encrypted.

## Test status

Live functional testing on **DALnet** confirmed:

- Configured channel report forwarding and private receipts.
- Case-insensitive target matching.
- Denial without the local staff +o flag.
- Acknowledgement of multiple reports with one public message and one
  NOTICE for a repeat reporter.
- Rolling limit of three reports per channel and rejection of the fourth.
- Acknowledgement does not reset the rate limit.
- Rejection of unknown channels and missing reasons.
- Self-report response and suppression of further nickname reports.
- Valid channel reports remain usable during the self-report cooldown.

All **54 mocked Tcl regression assertions** passed, covering additional
cases including pending expiration, cooldown expiry, nickname changes,
changed identity, independent targets, unavailable staff channel, malformed
input, IRC output length, and rehash behavior.

The alpha is the tested dev.1b implementation with its version label
changed. Other IRCds and prolonged deployment have not been independently
live-tested.

To run the regression checks:

```sh
tclsh tests/regression.tcl
```

## Credits and license

Historical origin: **IrCQNet ChanOps Report System**.

- Original author: unknown (possibly rmm; attribution unconfirmed).
- Historical revision: George (FireFoX), 2012.
- Independent modern implementation: FireFoX / FFX Projects, 2026.

The MIT license applies to the independent FFX implementation and
documentation, not the historical source. See LICENSE.

[FFX Projects](https://ffxprojects.site) |
[IRCHistory.eu](https://irchistory.eu) |
[GitHub](https://github.com/FFXProjects)
