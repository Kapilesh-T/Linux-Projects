# Linux Projects

Five educational Linux projects covering Bash scripting, file organization, password generation, system reporting and account management.

<p align="center">
  <a href="https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/usergroup-ci.yml"><img src="https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/usergroup-ci.yml/badge.svg" alt="User and group management CI"></a>
  <a href="https://github.com/Kapilesh-T/Linux-Projects/releases"><img src="https://img.shields.io/github/v/release/Kapilesh-T/Linux-Projects?display_name=tag" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Kapilesh-T/Linux-Projects" alt="MIT license"></a>
</p>

**Project navigation:** [Gallery](https://kapilesh-t.github.io/Linux-Projects/) · [Project index](#project-index) · [Quick start](#getting-started) · [Safety and testing](#safety-and-testing) · [Learning guide](LEARNING_GUIDE.md) · [Security policy](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [Releases](https://github.com/Kapilesh-T/Linux-Projects/releases) · [Actions](https://github.com/Kapilesh-T/Linux-Projects/actions) · [Wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki)

**Repository map:** The foundational directory contains introductory projects; the applied directory contains automation projects; assets/visuals contains explanatory diagrams; .github/workflows contains CI and release automation. Start with the [project index](#project-index), then use each project's own README for exact commands, dependencies and test scope.


**What this demonstrates:** safe automation patterns, explicit dry-run controls, and regression-tested behavior.

**What this does not demonstrate:** production hardening, a security audit of a real system, or independent authorship. Test on disposable files and authorized lab systems.

[Visual project gallery](https://kapilesh-t.github.io/Linux-Projects/) · [Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki)

[Author portfolio — Kapilesh T](https://kapilesh-t.github.io/Kapilesh-T/)

## Hands-on learning note

[Testing Bash file organizer dry-run mode in Termux](https://dev.to/kapilesh/testing-bash-file-organizer-dry-run-mode-in-termux-462n) — on 20 December 2026, two disposable sample files were classified as Images and Documents, with zero reported errors. The follow-up file listing confirmed both remained in the original temporary directory. This checks dry-run behavior for those two samples only; it does not establish production safety or general Android compatibility. The written DEV article is AI-generated from the learner's actual test.

## Visual overview

| Project | Preview |
| --- | --- |
| [Password Generator](%F0%9F%8C%B1%20Foundational/01-Password%20Generator/README.md) | <img src="%F0%9F%8C%B1%20Foundational/01-Password%20Generator/Screenshot.png" width="240" alt="Terminal screenshot of the password generator"> |
| [Linux Cheatsheet](%F0%9F%8C%B1%20Foundational/02-Linux%20Cheatsheet/README.md) | <img src="assets/visuals/cheatsheet.png" width="240" alt="Linux commands learning path from navigation and files to permissions and further topics"> |
| [System Reporter](%E2%9A%99%EF%B8%8F%20Applied/03-%20SYSTEM%20REPORTER/README.md) | <img src="assets/visuals/system-reporter.png" width="240" alt="System reporter collects Linux information, formats sections and produces a report"> |
| [File Organizer](%E2%9A%99%EF%B8%8F%20Applied/04-%20FILE%20ORGANIZER/README.md) | <img src="assets/visuals/file-organizer.png" width="240" alt="File organization flow from a scratch directory through preview, apply and undo"> |
| [User and Group Management](%E2%9A%99%EF%B8%8F%20Applied/05-%20USER%20AND%20GROUP%20MANAGEMENT/README.md) | <img src="assets/visuals/usergroup.png" width="240" alt="Local account management flow from identity checks and validation to dry run and explicit apply"> |

The password generator uses the existing screenshot; the other visuals are explanatory diagrams, not test screenshots.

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

## Source and releases

- [Latest main source ZIP](https://github.com/Kapilesh-T/Linux-Projects/archive/refs/heads/main.zip): use for reviewing current code and documentation.
- [Latest validated release](https://github.com/Kapilesh-T/Linux-Projects/releases/latest): use for the versioned, checksummed source archive.

The v1.2.4 version includes journal-failure handling, its regression fix, deterministic NUL-delimited file discovery, and updated documentation. Earlier v1.2.3 (18 December 2026) does not include these later changes. Historical tags and assets are preserved.

The [release workflow](https://github.com/Kapilesh-T/Linux-Projects/actions/workflows/publish-release.yml) reads VERSION, requires four successful same-commit checks and build provenance, and compares downloaded release bytes with the original CI checksums. See the [release page](https://github.com/Kapilesh-T/Linux-Projects/releases) and workflow logs for confirmed publication status.

## Author and license

Kapilesh T — [GitHub](https://github.com/Kapilesh-T) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/)

MIT — see [LICENSE](LICENSE).
