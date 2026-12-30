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
