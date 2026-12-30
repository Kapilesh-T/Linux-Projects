![Linux Projects — Bash scripting and safe automation](assets/visuals/linux-projects-hero.svg)

<div align="center"><img src="assets/visuals/linux-project-icon.svg" width="104" alt="Linux Projects repository icon"></div>

<div align="center">

[![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Linux](https://img.shields.io/badge/Platform-Linux-FCC624?style=for-the-badge&logo=linux&logoColor=111)](https://www.kernel.org/)
[![CI](https://img.shields.io/github/actions/workflow/status/Kapilesh-T/Linux-Projects/bash-ci.yml?branch=main&style=for-the-badge&label=Bash%20CI)](https://github.com/Kapilesh-T/Linux-Projects/actions)
[![License](https://img.shields.io/github/license/Kapilesh-T/Linux-Projects?style=for-the-badge)](LICENSE)

**Five hands-on projects. One practical Linux learning lab.**

[Project index](#-project-index) · [Architecture](docs/architecture.md) · [Getting started](#-quick-start) · [Safety](#-safety--testing) · [Releases](https://github.com/Kapilesh-T/Linux-Projects/releases)

</div>

[Linux project gallery](https://kapilesh-t.github.io/Linux-Projects/)

---


## 🌐 Maintainer & professional links

<div align="center">

[![Portfolio](https://img.shields.io/badge/Portfolio-Visit%20website-76B900?style=for-the-badge&logo=googlechrome&logoColor=white)](https://kapilesh-t.github.io/Kapilesh-T/)
[![GitHub](https://img.shields.io/badge/GitHub-Projects-181717?style=for-the-badge&logo=github)](https://github.com/Kapilesh-T)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Professional%20profile-0A66C2?style=for-the-badge&logo=linkedin)](https://www.linkedin.com/in/kapilesh-t/)
[![Google Developer](https://img.shields.io/badge/Google%20Developer-Profile-4285F4?style=for-the-badge&logo=google)](https://g.dev/kapilesht)
[![NVIDIA Developer](https://img.shields.io/badge/NVIDIA-Developer%20Forums-76B900?style=for-the-badge&logo=nvidia)](https://forums.developer.nvidia.com/u/kapilesh)
[![GitLab](https://img.shields.io/badge/GitLab-Profile-FC6D26?style=for-the-badge&logo=gitlab)](https://gitlab.com/tkapilesh2008)
[![DEV Community](https://img.shields.io/badge/DEV-Technical%20articles-0A0A0A?style=for-the-badge&logo=dev.to)](https://dev.to/kapilesh)
[![ORCID](https://img.shields.io/badge/ORCID-Researcher%20profile-A6CE39?style=for-the-badge&logo=orcid)](https://orcid.org/0009-0007-7786-8739)

</div>

**Project site:** [JAX benchmark showcase](https://kapilesh-t.github.io/jax-model-inference-benchmark/)

**Learning evidence:** [NVIDIA AI for All certificate details](https://www.linkedin.com/in/kapilesh-t/details/certifications/) · [Google Developer JAX/NVIDIA learning badge](https://me.developers.google.com/badges/playlists/scale-and-serve-jax-models-on-nvidia-gpus?u=kapilesht) · [NVIDIA community badge](https://me.developers.google.com/badges/nvidia-developer?u=kapilesht) · [Google Cybersecurity certificate verification](https://www.coursera.org/verify/FJLXEW1Q1BS0)

**Published technical notes:** [Linux file-organizer dry-run](https://dev.to/kapilesh/testing-bash-file-organizer-dry-run-mode-in-termux-462n) · [JAX CPU JIT timing exercise](https://dev.to/kapilesh/jax-jit-on-a-cpu-my-first-call-vs-second-call-timing-experiment-4mmf)


## Overview

Linux Projects is a collection of five educational projects covering Bash scripting, command-line workflows, system reporting, file organization and local account management.

<table>
<tr>
<td align="center" width="25%"><h2>05</h2><sub>Learning projects</sub></td>
<td align="center" width="25%"><h2>Bash</h2><sub>Primary language</sub></td>
<td align="center" width="25%"><h2>CI</h2><sub>Automated checks</sub></td>
<td align="center" width="25%"><h2>MIT</h2><sub>License</sub></td>
</tr>
</table>

**What this repository demonstrates:** safe automation patterns, explicit dry-run controls, regression-tested behavior and modular Bash scripting.

**What it does not claim:** production hardening, a security audit of a real system or independent authorship. Test on disposable files and authorized lab systems.

## 🧭 Project index

<table>
<tr>
<td width="50%" valign="top">

### 🌱 Foundational

**01 — Password Generator**

Generate configurable random passwords, show a strength indication and optionally copy or save output.

[Open project guide](%F0%9F%8C%B1%20Foundational/01-Password%20Generator/README.md)

**02 — Linux Cheatsheet**

A structured command reference covering navigation, files, permissions, processes, networking and more.

[Open project guide](%F0%9F%8C%B1%20Foundational/02-Linux%20Cheatsheet/README.md)

</td>
<td width="50%" valign="top">

### ⚙️ Applied

**03 — System Reporter**

Collect and format operating-system, CPU, memory, disk, network and process information.

[Open project guide](%E2%9A%99%EF%B8%8F%20Applied/03-%20SYSTEM%20REPORTER/README.md)

**04 — File Organizer**

Categorize files with preview, logging and undo support.

[Open project guide](%E2%9A%99%EF%B8%8F%20Applied/04-%20FILE%20ORGANIZER/README.md)

**05 — User and Group Management**

Validate and manage local accounts in a controlled lab environment.

[Open project guide](%E2%9A%99%EF%B8%8F%20Applied/05-%20USER%20AND%20GROUP%20MANAGEMENT/README.md)

</td>
</tr>
</table>

## 🖼️ Visual project gallery

| Password Generator | Linux Cheatsheet |
|---|---|
| <img src="%F0%9F%8C%B1%20Foundational/01-Password%20Generator/Screenshot.png" width="360" alt="Password generator terminal screenshot"> | <img src="assets/visuals/cheatsheet.png" width="360" alt="Linux cheatsheet learning path"> |

| System Reporter | File Organizer |
|---|---|
| <img src="assets/visuals/system-reporter.png" width="360" alt="System reporter workflow diagram"> | <img src="assets/visuals/file-organizer.png" width="360" alt="File organizer workflow diagram"> |

| User and Group Management |
|---|
| <img src="assets/visuals/usergroup.png" width="420" alt="User and group management workflow diagram"> |

*The password-generator image is an existing project screenshot. Other visuals are explanatory diagrams, not captured test output.*

## 🏗️ Architecture

See the full [repository architecture guide](docs/architecture.md) for the system map, project responsibilities, CI boundaries and safe-execution model.

![Linux Projects architecture map showing five independent tools, automated tests and safety boundaries](assets/visuals/linux-architecture-map.svg)

```mermaid
flowchart LR
    A[Project index] --> B[Foundational tools]
    A --> C[Applied tools]
    B --> D[Password Generator]
    B --> E[Linux Cheatsheet]
    C --> F[System Reporter]
    C --> G[File Organizer]
    C --> H[User & Group Management]
    D --> I[Tests and CI]
    F --> I
    G --> I
    H --> I
```

## 🚀 Quick start

### Requirements

- Linux with Bash 4.3 or newer for the File Organizer.
- Standard Linux command-line utilities.
- Optional utilities are documented in the relevant project guide.

### Clone the repository

```bash
git clone https://github.com/Kapilesh-T/Linux-Projects.git
cd Linux-Projects
```

Choose a project and read its README before running any script. Each project has its own commands and dependencies.

## 🛡️ Safety and testing

- Start with an unprivileged account.
- Test file operations in a disposable directory and use dry-run previews.
- The Password Generator's optional file output is plaintext; do not use it to store real credentials.
- Account-management apply operations belong in a disposable, snapshot-backed Linux environment.
- Review scripts before execution. Never test account or network operations on systems without authorization.
- Regression tests exist for the File Organizer, Password Generator, System Reporter and User and Group Management.
- See [GitHub Actions](https://github.com/Kapilesh-T/Linux-Projects/actions) for actual run results. Workflow definitions alone are not proof of a successful run.

## 📚 Documentation and project resources

| Resource | Description |
|---|---|
| [Architecture](docs/architecture.md) | Component map and safety boundaries |
| [Security policy](SECURITY.md) | Scope and vulnerability reporting |
| [Contribution guide](CONTRIBUTING.md) | Contribution expectations |
| [Visual project gallery](https://kapilesh-t.github.io/Linux-Projects/) | Browser-friendly project showcase |
| [Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki) | Additional notes |
| [Actions](https://github.com/Kapilesh-T/Linux-Projects/actions) | CI and workflow history |
| [Latest release](https://github.com/Kapilesh-T/Linux-Projects/releases/latest) | Versioned release and checksums |

## 🧪 Hands-on learning note

[Testing Bash file-organizer dry-run mode in Termux](https://dev.to/kapilesh/testing-bash-file-organizer-dry-run-mode-in-termux-462n) — two disposable sample files were classified as Images and Documents, with zero reported errors. Both remained in the original temporary directory. This is a two-file dry-run check, not proof of production safety or broad Android compatibility. The article is AI-generated from the learner's actual test.

## 🗺️ Planned learning topics

Authorized network scanning, log analysis, SSH auditing, file-integrity monitoring, disk-usage analysis, process and service monitoring, backup and restore, firewall management and server hardening.

These are planned learning topics, not completed implementations. Security exercises are limited to systems you own or are explicitly authorized to test.

## License and author

MIT License — see [LICENSE](LICENSE).

Maintained by [Kapilesh T](https://github.com/Kapilesh-T) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/) · [Portfolio](https://kapilesh-t.github.io/Kapilesh-T/).
