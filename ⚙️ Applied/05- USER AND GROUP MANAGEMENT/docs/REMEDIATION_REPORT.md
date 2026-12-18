# Project 05 — Security design and verification

This Bash learning project wraps Linux account-management commands with input checks, dry-run previews and explicit restrictions. It is intended for disposable Linux labs, not production identity administration.

## Design decisions

| Control | Purpose |
| --- | --- |
| Dry-run by default; explicit apply | Avoid accidental account changes |
| Root guard and fixed command search path | Restrict privileged operations |
| Exact local records and NSS checks | Reject ambiguous identities and conflicting numeric IDs |
| Locked passwords and nologin | Avoid creating interactive accounts unintentionally |
| Membership and primary-group checks | Reject unsafe deletions or inconsistent operations |
| Fixture-based tests | Exercise malformed records without touching host accounts |

The command interface and MIT attribution are retained. Development and remediation were AI-assisted; independent learner understanding has not been assessed.

## Verification

The [8 December 2026 hosted checks](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011398016) passed ShellCheck, 89 unprivileged regression checks, and regression plus 20 lifecycle checks in each Debian 13, Ubuntu 24.04 and Kali rolling disposable container. This is historical evidence, not a claim that every later revision was independently reviewed. For current status consult [CI history](https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/usergroup-ci.yml) and [test results](TEST_RESULTS.md).

## Limitations and reproduction

See [security policy](../SECURITY.md), [learning guide](../LEARNING_GUIDE.md) and [README](../README.md). Checks and privileged commands are not atomic; concurrent local account changes can invalidate earlier checks. Do not run apply operations on production hosts. Review the command arguments and reproduce the lifecycle in an authorized disposable container.

Reference: [Debian useradd documentation](https://manpages.debian.org/trixie/passwd/useradd.8.en.html).
