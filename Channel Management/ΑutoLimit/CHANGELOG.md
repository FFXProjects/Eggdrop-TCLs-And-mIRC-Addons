# Changelog

## 0.1.0-alpha — first public testing release

- Per-channel opt-in capacity calculation and native channel setting persistence.
- Fixed, percentage and hybrid modes, bounded limits and minimum free capacity.
- Independent scheduler timestamps, membership debounce, cooldown and asymmetric hysteresis.
- Synchronization, operator status, netsplit, auditorium and native chanmode guards.
- JOIN flood freeze; manual enforce, temporary pause and explicit-resume modes.
- Safe keep, remove and restore policies and manually assigned primary/standby roles.
- Management via Partyline and private NOTICE replies to IRC commands.
- Native owner/master write and channel-operator read-only access, validation and logging levels.
- Regression fix for the dev.3 command parser, immediate status display correction and retention of in-memory safety windows across connection loss.
- Development preview commands retained for manual testing.

## Development checkpoints

- dev.1: read-only configuration and capacity calculation; 11 scenario groups passed on a live Eggdrop (including rehash persistence).
- dev.2: real +l enforcement, scheduler, operator recovery, hysteresis and manual pause; live operational scenarios passed on DALnet.
- dev.3/dev.3a: integrated protection and controls; parser bug found during live testing and corrected in dev.3a.
