# Security policy

## Scope and supported environments

Educational local account management on disposable Debian-family Linux environments. Debian 13.3 was tested locally; Debian 13, Ubuntu 24.04 and Kali rolling were also tested in disposable hosted containers. See `docs/TEST_RESULTS.md` for the exact scope and remaining limitations. Do not install this as a privileged service or use it for production identity management.

## Threat assumptions

The operator controls an isolated lab, trusts Bash, the script, its environment and shadow utilities, and creates the test identities. Local account files and NSS are assumed to be readable and administered by trusted operators. No adversarial root, malicious NSS module, compromised executable or untrusted `BASH_ENV` is in scope. Do not execute unreviewed code with sudo.

## Controls

Dry-run by default; root and explicit `--apply` for changes; fixed CLI PATH; restricted names; quoted argument vectors; local record, ID range, name/ID NSS agreement and uniqueness checks; explicit locked password and nologin on creation; supplementary membership validation; same-name collision and deletion guards. The test-only file paths are set when sourcing in a trusted test shell, not exposed as CLI switches.

## Remaining limitations

- A lab name does not establish ownership, absence of privileges, or filesystem safety. Existing lab identities could be privileged, have usable credentials, SSH keys, or service access. Existing password locks and group administrator fields in gshadow are not verified. A locked password and nologin are not a complete access control policy.
- NSS may omit remote accounts or groups or return not-found during provider failures; keyed and enumeration checks are not exhaustive. Split groups and noncanonical/malformed selected records are rejected where detected. Audit reports enumerable duplicates, not a comprehensive identity audit.
- Time-of-check/time-of-use races remain between separate reads and writes; shadow tools use their own locks for their writes, but they do not make our prechecks transactional. A script-private lock would not serialize outside administrators/NSS and was not added. Never share the lab with concurrent administration.
- A userdel operation can affect gshadow, subordinate ID ranges, hooks, login records and other local state. The wrapper blocks same-named groups and visible local supplementary membership, but does not inspect all configuration-dependent effects or orphaned file ownership. No rollback, automatic restoration, or guarantee of atomic multi-step operations.
- Dry-run invokes reads and checks current state; it does not predict command success. Do not share real account listings, hashes or logs. Read-only commands do not query shadow; the integration test reads only the synthetic test user's password field for a boolean check and verifies absence at cleanup.

## Reporting

No private vulnerability-reporting channel has been verified. Before public publication, the maintainer should enable GitHub private vulnerability reporting in the repository's Security settings or configure another genuine private contact. Until then, avoid posting sensitive details in public issues; use a verified private channel agreed with the maintainer. No response-time commitment is made.
