# Repository architecture

This repository is a collection of five independent Linux learning projects. It is not one installable application: each project has its own entry point, documentation and (where implemented) tests.

## System map

```mermaid
flowchart TD
    U[User / learner] --> I[Project index and README]
    I --> P1[01 Password Generator]
    I --> P2[02 Linux Cheatsheet]
    I --> P3[03 System Reporter]
    I --> P4[04 File Organizer]
    I --> P5[05 User and Group Management]
    P1 --> T1[Password generator regression tests]
    P3 --> T3[System reporter regression tests]
    P4 --> T4[Organizer and installer tests]
    P5 --> T5[Parser, dry-run and isolated lifecycle tests]
    T1 --> CI[GitHub Actions]
    T3 --> CI
    T4 --> CI
    T5 --> CI
```

## Project boundaries

| Project | Entry point / content | Main responsibility | Important boundary |
|---|---|---|---|
| 01 — Password Generator | `password_generator.sh` | Generate configurable random passwords and optionally copy/save them | Optional saved output is plaintext; use a password manager for real credentials |
| 02 — Linux Cheatsheet | Topic Markdown files | Human-readable Linux command reference | Documentation only; commands must be checked against local `man` pages |
| 03 — System Reporter | `sysreport.sh` | Read system information and format a report | Offline by default; reports may contain hostnames, IPs, users and process details |
| 04 — File Organizer | `organizer.sh`, `lib/`, `config/` | Classify and move files with preview, logging and undo | Run first in a disposable directory; trusted config is sourced as Bash |
| 05 — User and Group Management | `bin/usergroup.sh` | Validate and manage lab-scoped local accounts and groups | Privileged apply operations belong only in a disposable VM/container |

## Quality and delivery

- Bash syntax and ShellCheck checks run through `.github/workflows/bash-ci.yml`.
- Project-specific regression checks run in CI for the password generator, system reporter and file organizer.
- The account-management project has its own workflow and isolated integration-test path; the explicit disposable flag is an acknowledgement, not an isolation detector.
- Secret scanning and release workflows are maintained separately. Consult the Actions run and release evidence for the exact commit and result; a workflow definition alone is not proof that a run passed.

## Safe execution model

1. Read the project README and inspect the script before execution.
2. Use an unprivileged account for ordinary learning tasks.
3. Use a disposable directory for file operations and preview with dry-run where available.
4. Use a disposable, snapshot-backed Linux environment for account-management apply/integration tests.
5. Keep generated passwords, private reports, logs and credentials out of version control.
6. Treat all example output as illustrative unless explicitly identified as captured test evidence.

## Repository layout

```text
.
├── README.md                 # Project catalogue and getting started
├── CONTRIBUTING.md           # Contribution and evidence policy
├── SECURITY.md               # Safe-use and vulnerability-reporting policy
├── .github/workflows/        # CI, secret scan and release automation
├── assets/visuals/           # Explanatory project diagrams
├── 🌱 Foundational/
│   ├── 01-Password Generator/
│   └── 02-Linux Cheatsheet/
└── ⚙️ Applied/
    ├── 03- SYSTEM REPORTER/
    ├── 04- FILE ORGANIZER/
    └── 05- USER AND GROUP MANAGEMENT/
```

## Scope and limitations

The projects are educational and are not production security products. Passing tests does not establish safety on every distribution or filesystem, and does not replace review of commands before use. Each project README is authoritative for its specific dependencies, commands, test coverage and limitations.

## Related documentation

- [Project index](../README.md#project-index)
- [Contribution guide](../CONTRIBUTING.md)
- [Security policy](../SECURITY.md)
- [Workflow history](https://github.com/Kapilesh-T/Linux-Projects/actions)


## Architectural layers and dependency direction

The repository has a **catalogue layer**, five **independent project units**, and a **verification/delivery layer**. These are organizational layers, not shared runtime packages.

```mermaid
flowchart TB
    subgraph Catalogue["Catalogue and documentation"]
      README["README / project index"]
      ARCH["Architecture and safety guidance"]
    end
    subgraph Projects["Independent project units"]
      P1["01 Password Generator"]
      P2["02 Linux Cheatsheet"]
      P3["03 System Reporter"]
      P4["04 File Organizer"]
      P5["05 User and Group Management"]
    end
    subgraph Assurance["Assurance and delivery"]
      STATIC["bash -n / ShellCheck"]
      TESTS["Project regression tests"]
      SECRET["History secret scan"]
      RELEASE["Release candidate / release checks"]
    end
    README --> P1
    README --> P2
    README --> P3
    README --> P4
    README --> P5
    P1 --> TESTS
    P3 --> TESTS
    P4 --> TESTS
    P5 --> TESTS
    P1 --> STATIC
    P3 --> STATIC
    P4 --> STATIC
    P5 --> STATIC
    STATIC --> RELEASE
    TESTS --> RELEASE
    SECRET --> RELEASE
```

**Dependency rule:** project scripts may depend on their own project-local libraries and documented system utilities. No project should import, source, or execute another project's implementation as an implicit shared service. Shared behavior should be extracted only when there is a demonstrated need, a stable interface, and tests for both callers.

## Project execution contracts

| Project | Input boundary | Side effects | Preferred verification |
|---|---|---|---|
| Password Generator | User-selected length/options | Optional clipboard or plaintext file output | Deterministic option validation plus randomness/format tests; never commit generated secrets |
| Linux Cheatsheet | Human-selected commands | None until a reader executes a command | Review command examples against target distribution and local manual pages |
| System Reporter | Host operating-system metadata | Writes a report when requested | Fixture-friendly output tests; redact host/user/network details before sharing reports |
| File Organizer | Source directory, rules and user options | Creates directories and moves files | Dry-run first; temporary-directory tests; verify undo and collision handling |
| User and Group Management | Explicit account/group arguments and execution mode | Privileged local account database changes | Unprivileged parser tests plus disposable-container integration tests |

## Trust boundaries and operational safety

- **Untrusted input:** filenames, directory contents, command-line arguments and imported configuration must be validated before they influence filesystem or account operations.
- **Configuration boundary:** the File Organizer currently sources its trusted Bash configuration. Do not treat arbitrary downloaded or user-supplied configuration as safe executable data.
- **Filesystem boundary:** file movement and undo are stateful operations. Preserve dry-run as the first inspection path and test collisions, missing files, permissions and partial failures in temporary directories.
- **Privilege boundary:** account-management apply operations modify host identity state. Keep them inside the explicitly disposable integration environment; a command-line flag is not proof that the host is disposable.
- **Information boundary:** system reports and logs can expose hostnames, IP addresses, usernames and process arguments. Review and redact before publication.
- **Credential boundary:** generated passwords and secrets must not enter Git history, screenshots, CI logs or issue reports.

## Verification traceability

| Change area | Minimum local check | CI evidence |
|---|---|---|
| Any Bash script | `bash -n` and ShellCheck | Bash quality workflow |
| Password Generator | `tests/test_password_generator.sh` | Password generator regression step |
| System Reporter | `tests/test_sysreport.sh` | System reporter regression step |
| File Organizer | Organizer and installer tests in a temporary workspace | Organizer and installer regression steps |
| User and Group Management | Unit/fixture tests without privileges; disposable integration tests for apply paths | Dedicated static/unit and container integration workflow |
| Release metadata or packaging | Version, changelog, checksums and release workflow review | Release-candidate and publish workflows |

A green workflow proves only that its configured checks passed for that commit and runner. It does not prove universal distribution compatibility, production hardening, or safety on an arbitrary host.

## Architecture change rules

1. Keep the five projects independently runnable and documented.
2. Prefer project-local modules over a repository-wide framework.
3. Add dependencies only when the standard shell utilities cannot meet a clearly documented requirement.
4. Keep destructive actions explicit, previewable and testable.
5. Add regression coverage before changing filesystem or account lifecycle behavior.
6. Update this map when entry points, project boundaries, privilege requirements or CI ownership change.
