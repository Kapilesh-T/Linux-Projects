# Changelog

## v1.2.0 — release candidate (not yet published)

Verified source revision: `8a45039d7c27a1a935e5067aa0e2bf0b4eb50975`.

- Improved Bash input validation, EOF handling and regression coverage.
- Hardened system reporting and file organizer argument handling.
- Added contribution guidance, dependency update configuration, secret scanning and release archive integrity checks.
- Preserved educational scope and defensive safeguards.

Verification at the source revision:
- [Bash quality checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800949165)
- [Usergroup checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800948882)
- [Secret scanning](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800948917)
- [Release candidate integrity](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/49800949078)

All four push workflows passed. The downloaded artifact was independently checked for ZIP integrity and its source archive SHA-256 matched the included manifest:

`50aa9d7c794a6b8b7ca5dff78ee697e9ff0835eb200399254056599fd10911ad`

Publication remains pending. Passing automated checks does not establish absence of vulnerabilities. Independent user testing and a comprehensive security review remain outside this verification.

## Earlier versions

See the [published releases](https://github.com/Kapilesh-T/Linux-Projects/releases) for historical release notes.
