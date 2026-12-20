# Linux Projects

A first-year engineering learning portfolio for Linux administration, Bash scripting and defensive cybersecurity. The projects below document practical skills in system inspection, file operations and safe automation. Each source project has its own setup and usage instructions.

## Project index

| Level | Project | What it demonstrates |
| --- | --- | --- |
| Foundational | [01 — Password Generator](%F0%9F%8C%B1%20Foundational/01-Password%20Generator/README.md) | Configurable random password generation, strength indication, clipboard integration and optional file output. |
| Foundational | [02 — Linux Cheatsheet](%F0%9F%8C%B1%20Foundational/02-Linux%20Cheatsheet/README.md) | Reference notes on navigation, filesystems, permissions, processes, networking, users and groups, storage, packages, shell scripting and security. |
| Applied | [03 — System Reporter](%E2%9A%99%EF%B8%8F%20Applied/03-%20SYSTEM%20REPORTER/README.md) | Reporting on OS, CPU, memory, disk, network, users, connectivity and top processes. |
| Applied | [04 — File Organizer](%E2%9A%99%EF%B8%8F%20Applied/04-%20FILE%20ORGANIZER/README.md) | File categorization, dry-run, recursive processing, logging, undo, modular Bash code and a regression test suite. |
| Applied | [05 — User and Group Management](%E2%9A%99%EF%B8%8F%20Applied/05-%20USER%20AND%20GROUP%20MANAGEMENT/README.md) | Lab-scoped account administration, local-record validation, dry-run safeguards, fixture and isolated lifecycle tests. |

## Getting started

Clone the repository:

```bash
git clone https://github.com/Kapilesh-T/Linux-Projects.git
cd Linux-Projects
```

Open the README for the project you want to explore. Follow its requirements and usage instructions before running any scripts.

### Requirements

- Linux with Bash 4.3 or newer (required by the File Organizer).
- Standard Linux command-line utilities; some optional features require additional tools. Refer to individual project documentation.

## Safety and testing

- These are educational projects, not production security tools.
- Test file-moving operations in a disposable directory with sample files first. Use the File Organizer's dry-run option and keep backups of important data.
- The Password Generator's optional file output stores passwords in plaintext. Avoid saving real credentials through that feature or committing generated passwords.
- Review scripts before execution; use ordinary user privileges unless a specific operation requires otherwise.
- Regression tests are included for the File Organizer, Password Generator, System Reporter and User and Group Management. The dedicated Project 05 workflow also defines disposable container integration checks. See [workflow history](https://github.com/Kapilesh-T/Linux-Projects/actions) for actual results; consult project-specific test reports for scope and limitations.
- The scripts are learning projects, some developed with AI assistance. Review and independently test the code before relying on it.
- See [SECURITY.md](SECURITY.md) for vulnerability reporting and project scope.

## Planned learning projects

The remaining planned topics are authorized network scanning, log analysis, SSH auditing, file integrity monitoring, disk usage analysis, process and service monitoring, backup and restore, firewall management and server hardening.

These are planned learning topics, not completed implementations. Future AI security work will follow Python, statistics and machine learning fundamentals; research results will be published only with reproducible experiments and measured evidence. Network and security exercises are limited to systems you own or are explicitly authorized to test.

## Release provenance

[v1.2.2](https://github.com/Kapilesh-T/Linux-Projects/releases/tag/v1.2.2) was published with verified build provenance and the permissive-umask fix. The subsequent [v1.2.3 release](https://github.com/Kapilesh-T/Linux-Projects/releases/tag/v1.2.3) was published on December 18, 2026, and includes opt-in network probing and stricter file organizer directory checks. Later main-branch changes, including journal-failure handling, its [order-independent regression fix](https://github.com/Kapilesh-T/Linux-Projects/pull/5) and deterministic NUL-delimited discovery, are not part of that historical release. The [release workflow](https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/publish-release.yml) reads VERSION, requires four same-commit checks and a build provenance attestation, then compares downloaded bytes with the original CI checksums. It records why publication is skipped and never replaces existing releases. Check [Releases](https://github.com/Kapilesh-T/Linux-Projects/releases) and workflow logs for actual publication and attestation status.

## Author and license

Kapilesh T — [GitHub](https://github.com/Kapilesh-T) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/)

MIT — see [LICENSE](LICENSE).
