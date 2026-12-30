# Linux System Information Reporter

[Repository home](../../README.md) · [Architecture](../../docs/architecture.md)

A simple Bash script that collects and displays useful information about a
Linux system — operating system details, CPU, memory, disk usage, network
configuration, logged-in users, internet connectivity, and the top
CPU-consuming processes.

This project was built as a Linux/Bash practice project. It validates its
command-line options, handles missing commands gracefully, and prints
consistent error messages.

[Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki/03-System-Reporter) · [Project gallery](https://kapilesh-t.github.io/Linux-Projects/)

## Visual overview

![System reporter collects Linux information, formats sections and produces a report](../../assets/visuals/system-reporter.png)

*Workflow diagram; not a captured execution screenshot.*


## Example output

Illustrative, sanitized output (not a captured system report).

```
==========================================
      SYSTEM INFORMATION REPORT
      Generated on: 2026-07-22 08:03:15
==========================================

----------------------------------------
OPERATING SYSTEM
----------------------------------------
Hostname     : my-machine
Distribution : Ubuntu 24.04.4 LTS
Kernel       : 6.8.0-generic
Architecture : x86_64
Uptime       : up 2 hours, 14 minutes

----------------------------------------
CPU INFORMATION
----------------------------------------
Model        : Intel(R) Core(TM) i5-1135G7
CPU cores    : 4
Load average : 0.15 (1 min), 0.09 (5 min), 0.05 (15 min)

... (memory, disk, network, users, connectivity, and top processes follow)
```

## Requirements

The script uses a couple of Bash-only features (like `<<<` here-strings), so
run it with `bash` or `./sysreport.sh` — not `sh sysreport.sh`, since some
minimal `/bin/sh` implementations (like `dash`) don't support them.

It only uses standard Linux command-line tools that ship with (or are
trivially available on) most distributions:

`bash`, `grep`, `cut`, `sed`, `awk`, `head`, `date`

For a fuller report, it will also use these tools **if they are installed**,
but works fine without them by falling back to reading files directly from
`/proc`:

`hostname`, `uname`, `uptime`, `nproc`, `free`, `df`, `ip` / `ifconfig`,
`who` / `w`, `ping`, `ps`

If any of the above are missing, the corresponding section of the report
simply says so (e.g. `Could not find 'df', skipping disk info.`) instead of
the script crashing.

Designed for common Linux distributions — Ubuntu, Debian, Fedora, Arch
Linux, Rocky Linux, CentOS, and similar. When an optional command is
missing it falls back to reading `/proc` directly, or reports the value as
unavailable.

## Usage

```bash
# Make it executable (only needed once, after downloading)
chmod +x sysreport.sh

# Print the report to the screen
./sysreport.sh

# Save the report to a file instead
./sysreport.sh -o report.txt

# Explicitly send one ICMP connectivity probe (off by default)
./sysreport.sh -p

# Verbose mode: show progress messages while the report is generated
./sysreport.sh -v

# Show help
./sysreport.sh -h
```

The `-o` option refuses existing paths, including symlinks. It creates a private report (mode 600) using a temporary file and no-overwrite publication. Choose a new filename.

Pressing `Ctrl+C` at any point exits cleanly with a short message instead of
leaving a half-finished report or a raw interrupt trace.

## How it's organized

The script is split into small, single-purpose functions, one per report
section (`show_os_info`, `show_cpu_info`, `show_memory_info`, and so on).
`generate_report` calls them in order to build the full report. This keeps
each piece easy to read, test, and explain on its own.

A few small helper functions are shared across sections:

- `command_exists` — checks if a command-line tool is installed before
  using it.
- `print_unavailable` — prints a consistent message when a tool is missing.
- `print_section_title` — prints the `---- TITLE ----` banner used above
  every section.
- `log_info` — prints progress messages, only shown in verbose (`-v`) mode.

## Testing and privacy

Run `bash tests/test_sysreport.sh` from this project directory. The suite uses a temporary directory, checks argument errors, private output and overwrite refusal, and runs with `-n` (no external ICMP probe). Offline reporting is the default; `-n` also explicitly selects it. Only `-p` enables an external ICMP probe. Reports can contain hostnames, IP addresses, usernames and process information: redact before sharing.

## Known limitations

- The disk usage fallback (used only when `df` is unavailable) reports on
  the root filesystem (`/`) only, not every mounted disk.
- The internet connectivity check relies on `ping` reaching `8.8.8.8`; this
  will report "no connection" on networks that block ICMP even if other
  traffic (like HTTPS) would work fine.
- Load average and process listing reflect a live Linux system and will not
  be meaningful on other Unix-like systems (macOS, BSD) since some of the
  underlying `/proc` files and `ps` output columns differ there.

## License

MIT — see [LICENSE](LICENSE).

---

## Maintainer links

[GitHub](https://github.com/Kapilesh-T) · [Portfolio](https://kapilesh-t.github.io/Kapilesh-T/) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/) · [Google Developer](https://g.dev/kapilesht) · [NVIDIA Developer Forums](https://forums.developer.nvidia.com/u/kapilesh) · [GitLab](https://gitlab.com/tkapilesh2008) · [DEV Community](https://dev.to/kapilesh) · [ORCID](https://orcid.org/0009-0007-7786-8739)
