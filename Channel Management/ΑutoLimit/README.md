# FFX AutoLimit System — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — original Eggdrop Tcl project by FireFoX.

Automatic IRC channel capacity management (+l) with independent settings for each managed channel.

> Alpha release: opt-in and intended for controlled testing. No automatic mode changes on a channel unless explicitly enabled. Always keep an operator available.

## Requirements

- Eggdrop 1.10.x with Tcl 8.6 or newer
- Eggdrop's server, IRC and channels modules
- A configured channel and an opped bot for enforcement
- A defined Eggdrop channel file for native persistent channel settings

## Installation

1. Copy the included Tcl file to the bot's scripts/ directory.
2. Add the following to the Eggdrop configuration, alongside your other script sources:

       source scripts/FFX-AutoLimit-v0.1.0-alpha.tcl

3. Remove any source lines for previous versions or other scripts that manage +l on the same channels.
4. Save the configuration and restart Eggdrop. The bot must receive the Eggdrop got-chanlist event before AutoLimit will make mode changes; if loading by rehash into an already joined bot and the status is WAIT_SYNC, have it rejoin the authorized test channel.
5. On the partyline, inspect the channel before enabling:

       .ffxlimit #YourChannel status
       .ffxlimitcheck #YourChannel 42

6. To enable:

       .ffxlimit #YourChannel on

   The bot waits for synchronization, recovery, operator privileges and all applicable safety guards. To disable and keep the existing +l:

       .ffxlimit #YourChannel set disable keep
       .ffxlimit #YourChannel off

Settings are written through Eggdrop's native savechannels when you use the management commands; if no channel file is configured, configure one before relying on persistence. Native .chanset can also be used: remember .chansave.

## Commands

| Partyline | In-channel equivalent | Action |
|---|---|---|
| .ffxlimit #channel help | !ffxlimit help | Commands and settings |
| .ffxlimit #channel status | !ffxlimit status | Read-only status |
| .ffxlimit #channel on | !ffxlimit on | Enable for this channel |
| .ffxlimit #channel off | !ffxlimit off | Disable; apply the configured disable policy when safe |
| .ffxlimit #channel set fixed 15 | !ffxlimit set fixed 15 | Validate and save a setting |
| .ffxlimit #channel run | !ffxlimit run | Schedule a recalculation; safety guards still apply |
| .ffxlimit #channel resume | !ffxlimit resume | Clear manual pause only; never clear flood/recovery/cooldown and never enable an OFF channel |

Channel commands reply privately via NOTICE. Global owners/masters and channel-specific owners/masters have write access. Recognized channel-specific operator flags or actual channel operators (for the in-channel command) have read-only access. Other users receive no public response. Permissions are based on native Eggdrop handles/hostmasks and channel flags; protect those identities and avoid overly broad owner/master hostmasks.

Additional read-only developer diagnostics (global owners/masters only):

    .ffxlimitcheck #YourChannel
    .ffxlimitcheck #YourChannel 100
    .ffxlimitstatus #YourChannel
    .ffxlimitrun #YourChannel

The optional number in ffxlimitcheck is a simulated user count: it never changes the real channel mode. ffxlimitrun schedules a real check, with safeguards, if the channel is enabled and synchronized.

## Settings

Every setting is independent per channel. Configure with .ffxlimit #channel set <setting> <value> or !ffxlimit set <setting> <value>.

| Setting | Default | Description |
|---|---:|---|
| mode | fixed | fixed, percent or hybrid |
| fixed | 10 | Fixed free-slot buffer (minimum 2) |
| percent | 20 | Percent of current observed users, rounded up (1–100) |
| minlimit | 10 | Minimum target limit (at least 1) |
| maxlimit | 0 | Maximum target limit; 0 = unlimited by this setting |
| minbuffer | 2 | Minimum free slots required for a safe target (at least 2) |
| period | 60 | Periodic check in seconds (10–3600) |
| debounce | 10 | Quiet period following membership changes (1–120s) |
| cooldown | 30 | Minimum seconds between requested mode changes (1–600s) |
| updelta | 5 | Required upward difference (at least 1) |
| downdelta | 5 | Required downward difference (at least 1) |
| flood | 1 | JOIN flood protection (1 on, 0 off) |
| floodjoins | 5 | JOIN threshold (2–1000) |
| floodwindow | 10 | Rolling JOIN window (1–300s) |
| freeze | 120 | Flood freeze duration (1–3600s) |
| override | pause | enforce, pause, or manual |
| overridetime | 300 | Temporary manual pause in seconds (1–3600) |
| disable | keep | keep, remove or restore |
| role | primary | primary or standby |
| loglevel | normal | errors, normal or debug |

Numeric limits are parsed as decimal and bounded by the signed 32-bit integer maximum. Individual IRC servers may impose smaller limits. A conflicting maximum/minimum configuration is rejected.

Fixed mode uses the fixed buffer. Percent mode uses ceil(users × percent / 100). Hybrid mode uses the greater of the two. The minimum free-slot buffer and minimum limit also apply; a nonzero maximum caps the target. AutoLimit refuses a capped target that fails the minimum free-slot requirement. The observed membership count includes the bot. Hysteresis avoids frequent 'small' changes, but a missing limit, a violated configured limit, or critically low free slots can trigger correction subject to other safeguards.

## Safeguards and operational behavior

- No +l changes before synchronization and operator status. A 15-second recovery delay follows membership synchronization or a regained +o.
- One repeating scheduler maintains independent due times for each channel; no duplicate timers after the script is sourced again.
- Autolimit never automatically requests channel operator privileges.
- JOIN/PART/KICK/QUIT and netsplit events are debounced; split returns do not count as new JOINs for flood protection.
- A JOIN flood freezes mode writes on that channel. Further qualifying JOIN events extend the freeze.
- A non-AutoLimit operator change triggers the configured override policy. enforce permits later corrections, pause waits overridetime seconds, manual waits for explicit resume. Existing manual holds are intentionally not silently cleared by a policy change.
- Safety windows survive a temporary disconnect/rejoin in the same interpreter; they do not persist across a full process restart. Mode ownership is cleared when membership is lost.
- +D/+d and unrecognized parameterized channel modes trigger conservative suspension rather than guessing membership or mode arguments; this is deliberately conservative across IRCds.
- If native Eggdrop chanmode explicitly manages +l or -l, AutoLimit suspends rather than fighting it.
- Primary sends changes; standby never sends them. Set the standby role before enabling a secondary bot. Coordination/failover is manual, not automatic botnet election.
- keep leaves +l unchanged. remove and restore act only when the bot can verify it managed the current limit, no later manual change or safety guard prevents it, and it has operator status. Restore additionally requires a known safe previous limit. When uncertainty exists, keep the current mode.
- Mode changes are requested through Eggdrop's mode queue, not assumed successful until observed. This script cannot undo a mode already accepted or queued for transmission.
- Normal logs use putlog and the bot's native logging/partyline settings; errors suppress routine messages and debug includes calculation details. A separate log can be enabled by editing the namespace variable separate_log to a path; it is disabled by default and has no built-in file rotation.

## Testing and support

Development versions were exercised on DALnet (live mode application, hysteresis, automatic JOIN/PART adjustment, loss/regain of operator status, manual override and resume, primary/standby, remove/restore and operator safety). Basic compatibility on IRCHistory (IRCu), including the JOIN-flood protection scenario, was confirmed by the project maintainer.

The included regression suite runs without touching an IRC server:

    tclsh tests/regression.tcl

These tests mock Eggdrop APIs; they are not a substitute for live IRC verification. The final alpha build adds safety-window retention and status refinements to the live-tested development version. A live DALnet smoke test confirmed version identity, mode application, disable and clearing manual hold while OFF. The complete mocked suite also passed 78 checks against this exact build.

Project: IRCHistory.eu / FFX Projects.

## License

MIT License (see LICENSE). Copyright (c) 2026 FireFoX / FFX Projects.

