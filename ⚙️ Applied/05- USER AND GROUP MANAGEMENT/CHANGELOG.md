# Changelog

## Remediation (unreleased)

- Retained the original CLI and MIT attribution; expanded compressed handlers and replaced two ambiguous AND/OR arithmetic checks with explicit conditions.
- Real fixture-based parsing distinguishes missing, nonlocal, duplicate and malformed records; checks canonical numeric IDs and exact minimum settings. Checks both local and NSS ID uniqueness plus keyed ID lookup.
- Reject trailing hyphens, names over 31 characters, cross-database name collisions, duplicate adds and removal of nonmembers. Require supplementary memberships removed before deleting a user; protect groups used by local or NSS-visible accounts.
- Explicitly pass empty supplementary groups to useradd; preserve locked password, nologin, dry-run, root guard and fixed PATH.
- Expanded regression tests and added isolated real lifecycle test, CI lint and distribution matrix. ShellCheck and hosted CI were pending during this initial remediation; see the hosted verification entry below.
- Consolidated prior REVIEW.md and test-results.txt into the remediation report and current test evidence. No Git history or release date manufactured.

## Repository packaging (unreleased)

- Place the project under `⚙️ Applied/05- USER AND GROUP MANAGEMENT/` and the dedicated workflow at repository root. Preserve the existing portfolio workflow.
- Rechecked the unchanged Bash scripts: syntax and 178 repeated regression executions passed. ShellCheck and hosted CI were pending during packaging; see the hosted verification entry below.

## Hosted verification — 8 December 2026

- Fixed two SC2015 test assertions and documented the intentional literal shell-injection fixture (SC2016).
- ShellCheck, the unprivileged regression suite, and all three disposable container integration jobs passed ([workflow](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011398016)).
- Updated compatibility and security documentation; retained original local test evidence.
