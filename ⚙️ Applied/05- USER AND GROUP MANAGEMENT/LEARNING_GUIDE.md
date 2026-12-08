# Learning guide — Linux users and groups

Work in a disposable VM, not your installed Kali system. You are learning the implementation, not claiming independent authorship. Read a small section, explain it aloud, then do the exercise without copying the answer.

## 1. Linux identity basics

User = account identity; group = shared permission identity. Tanglish: user-na individual account; group-na common permission set. UID is a user's numeric identity, GID a group's numeric identity. Kernel file ownership uses numbers, not the displayed name. Root UID 0 is privileged; ordinary UID ranges vary by system. A user has one primary group and may have supplementary groups. Example: a service account belongs primarily to `lab-base` and additionally to `lab-team` to access team resources. A group name can be misleading; verify permissions.

| File / interface | Meaning |
| --- | --- |
| `/etc/passwd` | `name:password-marker:uid:gid:gecos:home:shell`; `x` normally means shadow holds the password hash. |
| `/etc/group` | `name:password-marker:gid:member1,member2`; primary members need not appear in the list. |
| `/etc/shadow` | Restricted password hash/lock and aging data; never copy real contents into GitHub. |
| `/etc/login.defs` | Policy defaults including `UID_MIN`, `GID_MIN`, ranges; not all authorization rules. |
| NSS / `getent` | Name Service Switch queries configured sources (local files, LDAP, etc.). A keyed result and a full enumeration can differ. |

Read-only practice: `id`, `getent passwd root`, `getent group root`, `man 5 passwd`, `man 5 group`, `man 5 login.defs`, `man 1 getent`. Don't display shadow records. `getent passwd NAME` looks up a name, `getent passwd 1500` looks up a numeric UID. A not-found result does not prove every remote source is healthy.

## 2. Bash language essentials

- `#!/usr/bin/env bash`: selects Bash via PATH; call trusted Bash directly for privileged use. `set -euo pipefail`: exit on many unhandled failures, reject unset variables, propagate pipeline failures. `-e` has exceptions in conditions, functions and `||`; explicit checks are essential.
- `$1`, `$#`, `"$@"`, `shift`: first argument, argument count, preserved argument vector, drop first argument. Tanglish: quotes potta spaces/metacharacters argument-a than irukkum; command-a execute aagathu. Never turn untrusted text into code via `eval`.
- `local name=$1`: function-local variable; `$(...)`: capture stdout; exit status is separate. `if ! result=$(getent ...)` checks whether capture succeeded. `return 1` signals failure. `|| return 1` propagates a checked failure.
- `[[ ... ]]`, `=~` and regex: `^`/`$` anchor the entire string; `[a-z0-9]` matches a lowercase ASCII letter or digit in the C locale; `{0,25}` bounds repetition. A regex is not shell execution. `(( ... ))` is arithmetic: first validate digits to avoid surprising arithmetic interpretation.
- `IFS=: read -r ... <<< "$record"`: split a colon record on its fields; `-r` prevents backslash escape processing. `${record##*:}` selects the final colon field; `${result%%$'\n'*}` gets the count line. `%q` prints a shell-escaped preview, not an evaluation.
- AWK: `-F:` uses colon as field separator, `-v n="$name"` passes a variable, `$1` first field, `$3` numeric ID. `END` runs after input; `count+0` prints zero when no row matches. Capture AWK exit status separately from the count; otherwise I/O failure may be mistaken for no match.

Mini example using synthetic data only:

```bash
printf '%s\n' 'lab-demo:x:1500:1500::/none:/usr/sbin/nologin' |
  awk -F: '{print $1, $3, $4}'
# lab-demo 1500 1500
```

## 3. Important functions

| Function | Purpose and beginner explanation |
| --- | --- |
| `usage`, `fail`, `require_args` | Help, error on stderr, exact argument count. Wrong input-na stop. |
| `lab_name` | Restricts mutation names to approved ASCII pattern. It does not prove ownership. |
| `lookup` | Thin getent wrapper; test replaces only NSS lookup, not parsing. |
| `valid_id`, `record_valid` | Reject malformed or noncanonical IDs and wrong field counts before arithmetic. |
| `local_record` | Count matching lines in real local-format file. Exactly one valid record required. Missing/duplicate/malformed have distinct errors. |
| `minimum_id` | Read one positive canonical minimum from login.defs; reject missing, duplicate or malformed settings. |
| `count_id`, `unique_id` | Compare numeric ID counts in both local and NSS datasets and verify keyed ID lookup. |
| `absent` | Refuse a new name when NSS or a local file already contains it, or a lookup/read error is detected. |
| `checked_record` | Require NSS name lookup and local record to agree exactly. |
| `require_local_lab_group` | Check name, local group, minimum GID, unique ID; return GID on stdout. |
| `require_local_lab_user` | Check name, local user, minimum UID, unique ID, nologin, valid lab primary group; return primary GID. |
| `is_member` | Compare exact comma-delimited supplementary membership. `lab-a` must not match `lab-ab`. |
| `check_unused_group` | Look for primary GID use in local and NSS-visible passwd records. |
| `check_no_memberships` | Prevent user deletion from silently removing supplementary memberships. |
| `run_change` | Check executable, print arguments, exit on dry-run; apply only if root; run quoted command and check status. |
| `list_users`, `list_groups`, `inspect_user`, `audit_accounts` | Read-only views; no shadow lookup. Audit is not a complete security assessment. |
| `main` | Parse --apply and command, validate, dispatch, run. The entry-point guard avoids running main when sourced for tests. |

## 4. Execution flow and dry runs

Start → set fixed CLI PATH and C locale → check Linux/tools → parse command → check args/root for apply → validate names and account state → print exact argument preview → dry-run stops; apply executes shadow tool → report success/failure. Each command checks current state again, but checks and mutation are not atomic.

Example: synthetic `lab-alice` UID 1500, primary GID 1500, `lab-team` GID 1501, `lab-team` members `lab-alice`.

| Step | Input / result |
| --- | --- |
| Parse | `remove-member lab-alice lab-team`, apply=0 |
| Names | Both valid lab names |
| User | One local/NSS record, UID >= 1000, nologin, valid primary |
| Group | One local/NSS group, GID >= 1000, unique |
| Primary guard | 1500 != 1501 → continue |
| Membership | `,lab-alice,` matches exact token |
| Action | `Command: gpasswd -d lab-alice lab-team` |
| Dry-run | Exit 0, no change |

If the group is empty, the membership test returns false; removal is refused. If you pass the primary group, the primary guard stops it earlier. `--apply` must come first; root alone does not cause a change.

## 5. Shadow account tools

- `groupadd GROUP` / `groupdel GROUP`: create/delete a group. The tool rejects groups with known users/members before deletion.
- `useradd -M -N -g GROUP -G '' -s /usr/sbin/nologin -p '!' USER`: no created home, no same-name private group, existing primary group, empty supplementary group request, noninteractive shell, locked password marker. `-p` expects an encrypted value or lock marker, never a plaintext password. `userdel USER` removes the account without `-r`; subordinate IDs, hooks and other side effects may remain. File ownership isn't cleaned up automatically.
- `gpasswd -a USER GROUP` adds; `gpasswd -d USER GROUP` removes local supplementary membership. Primary group changes are deliberately outside scope.
- TOCTOU: check pannitu command run panna varaikkum another admin state change pannalaam. The check was true then, not necessarily now. Shadow writes have locks, but the wrapper is not a transaction. Snapshots and isolation are practical controls.

## 6. Testing and GitHub Actions

Run `bash -n` for syntax; `shellcheck -x` for lint; `bash tests/test.sh` for regression. The `check` helper captures output and exit status, compares independent expectations, and counts pass/fail. The fixture directory contains invented accounts; temporary copies are modified to test errors. `lookup` is mocked for deterministic NSS, but `local_record`, `minimum_id` and ID validation run for real. Root mock operations call shell functions; they never touch real account files. Integration uses actual shadow tools inside a disposable environment and verifies state after each stage. CI runs lint, regression and a container matrix using read-only checkout mounts, no network during tests, read-only GitHub permissions, pinned checkout action and timeouts. CI configuration is not proof of a successful run.

## 7. Independent exercises

1. Predict outputs/status for `lab-a`, `lab-a-`, `lab-a_b`, `lab-` and 31/32-character names. Verify with dry-runs.
2. Explain each field in a synthetic passwd record; modify a fixture to make GID nonnumeric and write a test for the real parser.
3. Add a regression case for `lab-a` versus `lab-ab` in `is_member`; run and explain the expected result.
4. Implement a harmless read-only `list-lab-users` command, keeping exact argument validation and no shadow query. Add at least three tests and document behavior.
5. Independently add a test for failed NSS enumeration and demonstrate that no mutation function is called. Do not mock the function being tested.
6. In a disposable VM only, take a snapshot, run the integration suite and record distro, Bash version and outcome. Explain why the same operation is forbidden on your daily-use machine.
7. Review the diff and identify one genuinely simpler implementation. Write a failing regression first, make the fix, rerun lint/tests, and explain tradeoffs.
8. Record a two-minute walkthrough in your own words. Show a safe dry-run, a rejected primary membership and a fixture test. Be honest about AI assistance.

## 8. Twenty technical interview questions

Answer without opening the guide first, then check your explanation against source/tests.

1. Why did you build this tool instead of directly running useradd?
2. What is the difference between UID and GID?
3. How do primary and supplementary groups differ?
4. Explain all seven passwd fields and four group fields.
5. Why should shadow never be published?
6. How does NSS differ from reading /etc/passwd directly?
7. What happens when keyed lookup and enumeration disagree?
8. Why reject duplicate local names and numeric IDs?
9. Why validate canonical numeric strings before Bash arithmetic?
10. What does the lab-name regex accept and reject?
11. What does `set -euo pipefail` guarantee, and what does it not guarantee?
12. What is the difference between `"$@"` and unquoted `$@`?
13. Explain command substitution and stderr versus stdout in this script.
14. How does AWK count and validate records?
15. What do the useradd flags do, and why is a locked password not a complete access prohibition?
16. Walk through remove-member and explain the primary-group and nonmember checks.
17. What are TOCTOU races and why can't the wrapper eliminate them?
18. Why does user deletion refuse supplementary memberships and same-named groups?
19. Which tests are real, which use fixtures, and which use mocks? What did the isolated lifecycle prove?
20. How would you reproduce CI locally, explain the remaining limitations, and describe your own contributions accurately?

Developer understanding is not measured yet. Complete the exercises and answer the interview questions independently before claiming proficiency.
