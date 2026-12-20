# Changelog

## v1.2.4 — journal safety and deterministic discovery

- Stop processing when an undo-journal append fails and retain completed/unprocessed files for recovery.
- Make the failure regression independent of filesystem traversal order.
- Sort file discovery bytewise with NUL delimiters; verify deterministic duplicate suffix assignment without breaking arbitrary filenames.
- Clarify source ZIP versus versioned release assets. Check the release and same-commit CI for publication evidence.

## v1.2.3 — published 18 December 2026

Published from commit `c3a8c2421afa2ebe9c343195020647da6c0022fe`; see the [release assets](https://github.com/Kapilesh-T/Linux-Projects/releases/tag/v1.2.3).

- Require explicit opt-in for external connectivity probes; offline reporting remains the default.
- Reject symlinked target aliases and unsafe user-owned directory trees before moves or undo.
- Add regression checks for these cases; pin Gitleaks to its upstream SHA-256 and refresh Action pins.
- The [source checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/50240325274) passed 25 organizer tests with 99 assertions plus installer, password and reporter tests at commit ba2f051.
- Publication required the same-commit gates; the release archive and checksum are available on the release page.

## v1.2.2 — published 18 December 2026

Published at [abc808f](https://github.com/Kapilesh-T/Linux-Projects/commit/abc808fc24cb24a7dc95025ab39bc4923c8007be). [Publication](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/50239757551) verified provenance and downloaded archive checksums.

- Fix File Organizer category directory creation with permissive caller umask.
- Add password alphabet assertions and avoid interpreting user-entered escape sequences.
- Replace identifying System Reporter screenshot with a sanitized text example; historical Git objects and releases are unchanged.
- Simplify Project 05 security design notes without removing AI-assistance disclosure.
- Verify release bytes against the prepublication CI manifest and require source archive provenance.
- Read the requested release tag from VERSION. Check the release page for actual publication.

## v1.2.1 — published 18 December 2026

Published at commit [13c64a2](https://github.com/Kapilesh-T/Linux-Projects/commit/13c64a2016e6dd3ef7e24aa95bc08c9245774dcc). [Publication workflow](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/50234731975) verified the downloaded archive.

- Added isolated, nonprivileged File Organizer installation/uninstallation regression tests for expected symlinks, unrelated files, dangling links and idempotence.
- Added CI checks for those installer/uninstaller cases.
- Keep the prior `v1.2.0` tag unchanged. The v1.2.1 workflow requires four successful checks against the exact current commit, then validates the downloaded release archive against SHA-256.
- No independent external review or claim of production security is implied.

Check the [release list](https://github.com/Kapilesh-T/Linux-Projects/releases) and [workflow](https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/publish-release.yml) for verified publication status.

## v1.2.0 — published 17 December 2026

The historical v1.2.0 source archive was published for commit [2306b307](https://github.com/Kapilesh-T/Linux-Projects/commit/2306b307daf622b6850608941e0ef25a6d9f9775). It predates later File Organizer safety fixes and installer tests. Archive digest is provided on the [published release](https://github.com/Kapilesh-T/Linux-Projects/releases/tag/v1.2.0).

### Earlier v1.2.0 preparation notes

Historical source revision: `8a45039d7c27a1a935e5067aa0e2bf0b4eb50975` (not the later published tag).

- Improved Bash input validation, EOF handling and regression coverage.
- Hardened system reporting and file organizer argument handling.
- Added contribution guidance, dependency update configuration, secret scanning and release archive integrity checks.
- Preserved educational scope and defensive safeguards.

Verification at the source revision:
- [Bash quality checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800949165)
- [Usergroup checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800948882)
- [Secret scanning](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800948917)
- [Release candidate integrity](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800949078)

All four listed workflows passed, including the CI-generated source archive checksum check. Independent verification of the downloaded archive remains pending.

That preparation note is historical. Passing automated checks does not establish absence of vulnerabilities. Independent user testing and a comprehensive security review remain outside this verification.

## Earlier versions

See the [published releases](https://github.com/Kapilesh-T/Linux-Projects/releases) for historical release notes.
