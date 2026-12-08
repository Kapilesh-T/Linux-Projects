# Executed test evidence

Environment: Debian GNU/Linux 13.3 (trixie), amd64; Bash 5.2.37. Tools observed: passwd 1:4.17.4-2; libc-bin 2.41-12+deb13u3; mawk 1.3.4.20250131-1; coreutils 9.7-3; util-linux 2.41.5-0+deb13u1; grep 3.11-4. `/usr/sbin/nologin` present (login package). These are observed versions, not minimum-version guarantees.

## Results

| Check | Outcome |
| --- | --- |
| Bash syntax: bin/usergroup.sh, tests/test.sh, tests/integration.sh | Passed |
| Regression: root-context shell | 89 passed, 0 failed |
| Regression: non-root shell (UID/GID 65534, cleared supplementary groups) | 89 passed, 0 failed |
| Actual isolated account lifecycle | 20 passed, 0 failed |
| Outer account files compared before and after integration | Six files unchanged |
| ShellCheck | Not executed: binary absent, network DNS/download unavailable |
| GitHub Actions | Not executed: no publication authorized |
| Ubuntu / Kali runtime | Not executed: no Docker/Podman or distro images available here |

**198 passing check executions** across two regression contexts and one lifecycle. Repeated regression cases across contexts are not 198 distinct test cases. No coverage percentage is claimed. No known failing executed test remained at final run.

## Isolation method and reproducibility

The real account lifecycle ran against a minimal synthetic filesystem built in a temporary directory, using copies of installed Debian Bash, GNU utilities, glibc libraries and shadow tools, and invented root-only initial account records. No host account files were mounted or copied into that root; no real credentials were used. `unshare --user --map-root-user --mount --pid --net --fork` established separate user/mount/PID/network namespaces; mounts were made private, then `chroot` entered the synthetic tree. Real account tools changed only the synthetic files. No full distro boot, PAM/SSH authentication, full UID mapping, hostile-root containment or production compatibility was tested. The six outer account databases were hashed before and checked afterward; raw hashes are not included.

To reproduce using a normal disposable VM, take a snapshot, install dependencies from the distro's package manager, extract the project and run:

```bash
for script in bin/*.sh tests/*.sh; do bash -n "$script" || exit; done
shellcheck -x bin/*.sh tests/*.sh
bash tests/test.sh
sudo bash tests/test.sh
sudo bash tests/integration.sh --disposable
```

Only run the last command on a disposable environment with no host account mounts. `--disposable` acknowledges this requirement but is not a VM detector. If failure occurs, discard the VM or container. A fresh Ubuntu/Debian/Kali container can also run the included CI workflow's commands; Docker images and package versions may change.

## Compatibility matrix

| Distribution / version | Bash | Test coverage | Result | Limitations |
| --- | --- | --- | --- | --- |
| Debian 13.3 amd64 | 5.2.37 | Syntax; root/non-root live reads and fixtures; synthetic chroot real lifecycle | Passed within scope | No ShellCheck; minimal chroot, not full VM or external NSS |
| Ubuntu 24.04 | Not measured | Planned CI matrix | Unverified | No local image/runner |
| Kali rolling (installed release not assumed) | Not measured | Planned CI matrix | Unverified | Rolling packages; no local image/runner |
| Bash 4+ | Not tested below 5.2.37 | Intended syntax compatibility | Unverified below measured version | Run on each target |

## Actual output — root context

```text
PASS syntax
PASS help
PASS live user list
PASS live group list
PASS live root inspection
PASS live audit
PASS unknown command
PASS extra arguments
PASS reject apply without command
PASS reject apply with help
PASS reject apply with audit
PASS reject option injection
PASS reject shell metacharacters
PASS reject root
PASS reject privileged group
PASS new group plan
PASS existing group denied
PASS lookup failure is fail closed
PASS new user plan
PASS existing user denied
PASS missing group denied
PASS low GID denied
PASS add member plan
PASS remove member plan
PASS primary membership denied
PASS primary group deletion denied
PASS nonempty group deletion denied
PASS empty group deletion plan
PASS user deletion plan
PASS delete member refused
PASS low UID denied
PASS interactive shell user denied
PASS remote user denied
PASS reject ambiguous UID
PASS reject ambiguous GID
PASS reject new user in ambiguous group
PASS explicit password lock
PASS duplicate UID detected
PASS duplicate GID detected
PASS already supplementary member
PASS not a supplementary member
PASS missing user
PASS missing target group
PASS invalid user name
PASS invalid group name
PASS empty username
PASS empty command
PASS missing argument
PASS trailing hyphen
PASS internal hyphen
PASS minimum length
PASS maximum length
PASS too long
PASS substitution string
PASS unexpected option
PASS same-name group refusal
PASS no supplementary defaults
PASS fixture valid user
PASS fixture valid group
PASS fixture missing user
PASS fixture missing group
PASS fixture UID_MIN
PASS fixture GID_MIN
PASS duplicate local user
PASS duplicate user refused through main
PASS duplicate local group
PASS malformed numeric user
PASS malformed short user
PASS malformed group ID
PASS out of range ID
PASS malformed group field count
PASS malformed member list
PASS hidden local numeric alias
PASS hidden local duplicate GID
PASS hidden name creation refused
PASS duplicate minimum
PASS malformed minimum
PASS zero minimum
PASS missing minimum
PASS comment after minimum
PASS unexpected trailing minimum text
PASS missing configuration file
PASS missing local database
PASS hidden local primary group use
PASS missing executable fails even in dry-run
PASS group name collides with user
PASS dry-run does not invoke mock
PASS apply invokes mock
PASS apply failure propagates

RESULT: 89 passed, 0 failed

```

## Actual output — non-root context

```text
PASS syntax
PASS help
PASS live user list
PASS live group list
PASS live root inspection
PASS live audit
PASS unknown command
PASS extra arguments
PASS reject apply without command
PASS reject apply with help
PASS reject apply with audit
PASS reject option injection
PASS reject shell metacharacters
PASS reject root
PASS reject privileged group
PASS new group plan
PASS existing group denied
PASS lookup failure is fail closed
PASS new user plan
PASS existing user denied
PASS missing group denied
PASS low GID denied
PASS add member plan
PASS remove member plan
PASS primary membership denied
PASS primary group deletion denied
PASS nonempty group deletion denied
PASS empty group deletion plan
PASS user deletion plan
PASS delete member refused
PASS low UID denied
PASS interactive shell user denied
PASS remote user denied
PASS reject ambiguous UID
PASS reject ambiguous GID
PASS reject new user in ambiguous group
PASS explicit password lock
PASS duplicate UID detected
PASS duplicate GID detected
PASS already supplementary member
PASS not a supplementary member
PASS missing user
PASS missing target group
PASS invalid user name
PASS invalid group name
PASS empty username
PASS empty command
PASS missing argument
PASS trailing hyphen
PASS internal hyphen
PASS minimum length
PASS maximum length
PASS too long
PASS substitution string
PASS unexpected option
PASS same-name group refusal
PASS no supplementary defaults
PASS fixture valid user
PASS fixture valid group
PASS fixture missing user
PASS fixture missing group
PASS fixture UID_MIN
PASS fixture GID_MIN
PASS duplicate local user
PASS duplicate user refused through main
PASS duplicate local group
PASS malformed numeric user
PASS malformed short user
PASS malformed group ID
PASS out of range ID
PASS malformed group field count
PASS malformed member list
PASS hidden local numeric alias
PASS hidden local duplicate GID
PASS hidden name creation refused
PASS duplicate minimum
PASS malformed minimum
PASS zero minimum
PASS missing minimum
PASS comment after minimum
PASS unexpected trailing minimum text
PASS missing configuration file
PASS missing local database
PASS hidden local primary group use
PASS missing executable fails even in dry-run
PASS group name collides with user
PASS dry-run does not invoke mock
PASS CLI apply rejects non-root
PASS apply rejects non-root

RESULT: 89 passed, 0 failed

```

## Actual output — isolated lifecycle

```text
PASS 01 unique names absent
PASS 02 dry-run leaves group absent
PASS 03 created primary and supplementary groups
PASS 04 dry-run leaves user absent
PASS 05 created user
PASS 06 UID/GID meet policy and primary group matches
PASS 07 password locked
PASS 08 noninteractive shell
PASS 09 home directory not created
PASS 10 no initial supplementary group
PASS 11 nonmember and primary-group removal refused
PASS 12 added supplementary member
PASS 13 supplementary membership verified
PASS 14 unsafe deletion plans refused
PASS 15 duplicate addition refused
PASS 16 removed supplementary member
PASS 17 membership removal verified
PASS 18 deleted user
PASS 19 deleted groups
PASS 20 all test identities absent in NSS and local files
INTEGRATION RESULT: 20 checks passed

```

## Outer account database verification

```text
/etc/passwd: OK
/etc/group: OK
/etc/shadow: OK
/etc/gshadow: OK
/etc/subuid: OK
/etc/subgid: OK
```

## Repository upload packaging check

The original 89-case suite was rerun from the extracted final archive: 89/89 as root and 89/89 as an unprivileged user (`runuser -u nobody`). All three Bash scripts passed `bash -n`. No new live account mutations were attempted. The previously recorded 20 lifecycle checks apply to the unchanged Bash source and test scripts. The standalone workflow was relocated to the repository root as `.github/workflows/usergroup-ci.yml` and its run working directory set to this project folder. Hosted CI and ShellCheck remain unexecuted.

## Hosted CI follow-up — 8 December 2026

The preceding sections are historical local test evidence. Hosted CI subsequently ran on commit `27e73c78cec857a3ed7b920c5df2dd2e67363cd3`. The initial hosted run exposed two SC2015 findings and one intentional SC2016 literal; explicit conditions and a narrowly scoped lint annotation resolved them without relaxing assertions.

[Successful workflow and job logs](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011398016)

| Environment | Bash | Regression | Lifecycle |
| --- | --- | --- | --- |
| Ubuntu runner, unprivileged | Not recorded | 89/89 | Not run |
| Debian 13 container | 5.2.37 | 89/89 | 20/20 |
| Ubuntu 24.04.5 LTS container | 5.2.21 | 89/89 | 20/20 |
| Kali rolling container | 5.3.15 | 89/89 | 20/20 |

Bash syntax and ShellCheck passed in the static job. Total: 416 passing check executions (356 regression and 60 lifecycle), not 416 distinct cases. The hosted integration jobs used disposable containers with no host account database mounts. Full booted VMs, external NSS, PAM/SSH authentication and developer understanding remain outside this evidence.

## Container supply-chain follow-up

The three workflow base images are now pinned to the manifest digests observed in successful main-branch run [48011857450](https://github.com/Kapilesh-T/Linux-Projects/actions/runs/48011857450). Package installation remains intentionally current against distribution repositories, so the full build is not bit-for-bit reproducible. Review and update the digests periodically to receive base-image security fixes. Consult workflow history for results on each new commit.
