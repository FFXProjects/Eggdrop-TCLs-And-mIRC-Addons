# Changelog

All notable changes to FFX XLogin will be documented
in this file.

This project follows Semantic Versioning
(MAJOR.MINOR.PATCH).

## [Unreleased]

### Planned

- GNUWorld X authentication confirmation.
- Improved handling of network-specific responses.

## [2.0.0] - 2026-12-10

First GitHub edition of FFX XLogin.

### Added

- Standard Edition without IRC Operator authentication.
- IRCOp Edition with automatic O:Line authentication.
- Integrated configuration section.
- Configurable IRC network and GNUWorld service address.
- Configurable automatic user modes.
- Network name validation.
- IRC parameter validation.
- IRC command length validation.
- Duplicate authentication request protection.
- Automatic reconnection handling.
- OPER success detection (numeric 381).
- OPER failure detection (numerics 464 and 491).
- Protection against loading both editions simultaneously.
- Installation and configuration documentation.
- MIT License.
- SPDX license identifiers.
- Copyright and author attribution.

### Changed

- Modernized Tcl architecture.
- Namespace-based variable and procedure isolation.
- Improved event binding management.
- Standardized FFX Projects coding headers.
- Improved partyline logging.
- Simplified user configuration.
- Renamed the OPER Edition file to xlogin-ircop.tcl.
- Updated repository structure and documentation.

### Fixed

- Corrected documentation paths and file references.
- Moved Standard Edition validation before configuration
  initialization to prevent accidental configuration
  replacement when both editions are loaded.

### Security

- No real credentials included in distributed scripts.
- Validation of authentication parameters.
- Protection against IRC command injection.
- Authentication messages do not explicitly log passwords.
- TLS with certificate verification recommended.
- Restricted filesystem permissions recommended.
- Least privilege recommendations for IRC Operator accounts.

### Compatibility Targets

- Eggdrop 1.10.x
- Tcl 8.6+
- GNUWorld X Services
- Undernet and compatible IRCu-based networks

### Live Testing and Release Validation

Completed on December 10, 2026.

- Standard Edition successfully tested on Undernet.
- IRCOp Edition successfully tested on IRCHistory.
- GNUWorld X authentication verified.
- IRC Operator authentication verified.
- Automatic user modes verified.
- Automatic reconnect behavior verified.
- Rehash protection verified.
- Duplicate authentication protection verified.
- All performed live functional tests passed.
- No code changes required during live testing.

### Pre-release Credential Audit

- 23 commits scanned.
- 21 unique file versions reviewed.
- 24 credential declarations checked.
- Zero potential credential issues detected.

The audit covered known credential declarations
throughout the available repository history.

### Release Status

Stable / Live Tested.

Exhaustive invalid configuration testing was not performed.
Compatibility outside the tested environments is not guaranteed.

### Known Limitations

- X authentication success is not confirmed.
- User modes are requested without waiting for X confirmation.
- Credentials are stored in the local Tcl configuration
  as plaintext.
- Server-specific authentication responses may differ.

---

## License

MIT License.

Copyright (c) 2026 FireFoX - FFX Projects.

See LICENSE for full license terms.

---

Maintained by FireFoX - FFX Projects.

Website: https://ffxprojects.site

GitHub: https://github.com/FFXProjects

Preserving the past, building the future.
