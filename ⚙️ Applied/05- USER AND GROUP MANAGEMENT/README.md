# 05 — User and Group Management

[Repository home](../../README.md) · [Architecture](../../docs/architecture.md)

A small Bash utility for inspecting Linux identities and practicing defensive local account administration. Manual account-management commands can be easy to misuse; this project adds explicit validation, predictable previews and repeatable tests around them. It is a learning tool, not a replacement for enterprise identity management.

[Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki/05-User-and-Group-Management) · [Project gallery](https://kapilesh-t.github.io/Linux-Projects/)

## Visual overview

![Local account management flow from identity checks and validation to dry run and explicit apply](../../assets/visuals/usergroup.png)

*Lab workflow diagram; not a captured execution screenshot.*


## Requirements and installation

Use a disposable Debian-family Linux VM for administrative changes. Bash 4+ is the intended minimum (only 5.2.37 has been tested). The system needs `getent`, `awk`, `id`, `sort`, `cat`, `useradd`, `userdel`, `groupadd`, `groupdel`, `gpasswd` and an executable `/usr/sbin/nologin` or `/sbin/nologin`. The tests also use GNU coreutils and `grep`.

Extract the project, enter its directory, and run:

```bash
chmod +x bin/usergroup.sh
./bin/usergroup.sh --help
./bin/usergroup.sh list-users
./bin/usergroup.sh list-groups
./bin/usergroup.sh inspect root
./bin/usergroup.sh audit
```

## Commands

| Command | Purpose |
| --- | --- |
| `create-group GROUP` | Plan or create a lab group |
| `create-user USER GROUP` | Plan or create a locked, noninteractive account with an existing lab primary group |
| `add-member USER GROUP` | Add an absent supplementary membership |
| `remove-member USER GROUP` | Remove an existing local supplementary membership |
| `delete-user USER` | Delete a lab account after its local supplementary memberships are removed |
| `delete-group GROUP` | Delete a group not used as a primary or supplementary group |

Every lab command is a dry-run unless `--apply` is the first argument. Dry-run validates current state and prints shell-escaped arguments; it does not reserve a name or simulate future state. It still needs the relevant tools and readable account files. Applying changes requires root.

### Disposable VM exercise

Take a snapshot first. Check that the three names below are unused in both user and group databases; change them if necessary. Run each command separately and stop on errors. Never use this example against your daily-use or production OS.

```bash
./bin/usergroup.sh create-group lab-research
sudo ./bin/usergroup.sh --apply create-group lab-research
sudo ./bin/usergroup.sh --apply create-group lab-audit
./bin/usergroup.sh create-user lab-student lab-research
sudo ./bin/usergroup.sh --apply create-user lab-student lab-research
./bin/usergroup.sh add-member lab-student lab-audit
sudo ./bin/usergroup.sh --apply add-member lab-student lab-audit
./bin/usergroup.sh inspect lab-student
sudo ./bin/usergroup.sh --apply remove-member lab-student lab-audit
sudo ./bin/usergroup.sh --apply delete-user lab-student
sudo ./bin/usergroup.sh --apply delete-group lab-audit
sudo ./bin/usergroup.sh --apply delete-group lab-research
```

## Security design

- Lab names are 5–31 ASCII characters: `lab-` followed by 1–27 lowercase letters, digits or internal hyphens. The suffix starts and ends with a letter or digit. User and group names cannot collide on creation; user deletion refuses a same-named group.
- Existing targets must have one well-formed local record, matching NSS name/ID lookups, unique local and enumerable NSS IDs, and an ID at least the positive configured `UID_MIN`/`GID_MIN`. Missing or duplicate minimum settings are rejected. Existing lab users must also have a lab primary group and `nologin` shell.
- Creation requests `useradd -M -N -g GROUP -G '' -s NOLOGIN -p '!' USER`: no new home, no private group, no requested supplementary groups, a noninteractive shell and locked password. A locked password is not a universal login/access prohibition. Existing password state is not rechecked by this utility.
- Fixed PATH for CLI execution, strict name validation, quoted arguments and no `eval`. Group changes require exact local supplementary membership; primary memberships are not changed. Read-only reporting does not query the shadow database or display password fields.

A prefix is not an ownership or privilege boundary. NSS enumeration can be incomplete, permissions may change between checks and writes (TOCTOU), and shadow utilities can have configuration-dependent side effects. The script does not implement transactions, automatic rollback or filesystem ownership cleanup. Use snapshots and only identities you created for the lab. See [SECURITY.md](SECURITY.md).

## Tests

```bash
for script in bin/*.sh tests/*.sh; do bash -n "$script" || break; done
bash tests/test.sh
shellcheck -x bin/*.sh tests/*.sh
```

The regression suite runs harmless live queries, real parsers against synthetic files, NSS fixtures, dry-runs and mocked command execution. For a real lifecycle test, **only in a disposable VM or isolated container** with no host account mounts:

```bash
sudo bash tests/integration.sh --disposable
```

The explicit flag is an acknowledgement, not an isolation detector. Failure may leave test identities in that disposable environment; discard it rather than attempting blind cleanup. The test verifies password locking without printing shadow contents. The repository workflow `.github/workflows/usergroup-ci.yml` runs from this project directory and is configured for lint and tests, including a Debian/Ubuntu/Kali container matrix. The existing portfolio workflow is unchanged.

### Compatibility and evidence

| Environment | Bash | Executed result |
| --- | --- | --- |
| Debian 13.3 amd64 | 5.2.37 | 89 root + 89 non-root checks passed; 20 isolated lifecycle checks passed in a minimal Debian chroot with namespaces |
| Ubuntu 24.04.5 LTS | 5.2.21 | Hosted disposable container: 89 regression and 20 lifecycle checks passed |
| Kali rolling | 5.3.15 | Hosted disposable container: 89 regression and 20 lifecycle checks passed |

Hosted ShellCheck and the Debian 13, Ubuntu 24.04 and Kali rolling container matrix passed on 8 December 2026 ([workflow evidence](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011398016)). Container testing does not establish full desktop, PAM or external NSS compatibility. See [test evidence](docs/TEST_RESULTS.md) and [remediation report](docs/REMEDIATION_REPORT.md) for scope, limitations and reproducibility notes.

## Learning and license

Practice Bash functions, exit statuses, quoting, regular expressions, AWK, Linux identity records, NSS, least privilege and test design. The [learning guide](LEARNING_GUIDE.md) includes exercises and interview questions. AI-assisted development; independent learner review and competency assessment are pending. MIT, copyright Kapilesh T — see [LICENSE](LICENSE).

---

## Maintainer links

[GitHub](https://github.com/Kapilesh-T) · [Portfolio](https://kapilesh-t.github.io/Kapilesh-T/) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/) · [Google Developer](https://g.dev/kapilesht) · [NVIDIA Developer Forums](https://forums.developer.nvidia.com/u/kapilesh) · [GitLab](https://gitlab.com/tkapilesh2008) · [DEV Community](https://dev.to/kapilesh) · [ORCID](https://orcid.org/0009-0007-7786-8739)
