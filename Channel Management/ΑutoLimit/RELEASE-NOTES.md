# Public alpha release

Release date: 20 December 2026.

- Development version: live-tested on DALnet; core and control scenarios passed.
- IRCHistory / IRCu: compatibility and JOIN-flood protection confirmed by the project maintainer.
- Final alpha: live DALnet smoke test passed, including version identification, +l application, disable and resume while disabled.
- Exact final build: 78/78 mocked Tcl regression checks passed.
- License: MIT.
- This remains an alpha; broader IRCd interoperability, unusual mode configurations and extended-duration behavior should be tested before a stable release.
- Timer safety state is in-memory only, not saved across a full process restart.

The package is prepared for public distribution. Public upload is a separate step.
