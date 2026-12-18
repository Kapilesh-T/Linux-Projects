# Changelog

## v1.2.1 — prospective validated release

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
