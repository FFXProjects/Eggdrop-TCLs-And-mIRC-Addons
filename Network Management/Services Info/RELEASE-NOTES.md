# FFX Services Info v0.1.0-alpha

First public alpha of the FFX IRC registration information utility.

- One `!info` command for nickname/account and channel lookups.
- Automatic discovery of registration services.
- GNUWorld/CService and DALnet workflows verified live.
- Full NickServ/ChanServ addressing on DALnet.
- Results delivered exclusively via private NOTICE.
- INVISIBLE/LANG and non-expiring nickname recognition.
- Immediate, differentiated not-found feedback.
- HALT ALL for unsupported or inconclusive service discovery.
- Light, dependency-free Tcl with controlled request scheduling.

## Installation

Follow README.md, configure the command channel, review trusted service
host identities, and enable using `.chanset #channel +ffxinfo`.

## Verification

94 mocked regression assertions pass. Live tests on IRCHistory and DALnet
confirmed the normal and negative INFO workflows. This alpha is the
dev.2d implementation with a new version label only.

The remaining visible GNUWorld fields, alternative service reply formats,
and live alert delivery require further verification. No service credentials,
administrative access or existing bot flood settings are installed or
changed. Use a normal non-privileged bot account.

Original implementation by FireFoX / FFX Projects. MIT license.
