# linux-file-organizer

[Repository home](../../README.md) · [Architecture](../../docs/architecture.md)

A safe, dependency-free Bash CLI utility that organizes files in a
directory into category folders by file type — with dry-run preview,
recursive scanning, duplicate-safe renaming, logging, and undo.

Built as a Linux/Bash portfolio project with a deliberate focus on the
things that actually break naive file-organizing scripts: filenames with
spaces and unicode, accidental overwrites, symlink traversal, and
runaway self-recursion.

[Project wiki](https://github.com/Kapilesh-T/Linux-Projects/wiki/04-File-Organizer) · [Project gallery](https://kapilesh-t.github.io/Linux-Projects/)

## Visual overview

![File organization flow from a scratch directory through preview, apply and undo](../../assets/visuals/file-organizer.png)

*Safe workflow diagram; not a captured execution screenshot.*


## Learner dry-run experiment (20 December 2026)

[Read the actual Termux test report on DEV](https://dev.to/kapilesh/testing-bash-file-organizer-dry-run-mode-in-termux-462n). The learner ran `--dry-run` on a disposable directory containing `photo.jpg` and `notes.txt`. Two files were scanned and planned, none skipped, and zero errors were reported. A subsequent `find "$sandbox" -type f` confirmed that both were still directly in the temporary directory. This is a limited personal test, not a general Termux compatibility or safety guarantee; moves, undo and conflicting names were not tested in that session. The report was AI-generated from the learner's own terminal evidence.

## Features

- **Type-based categorization** — Images, Videos, Audio, Documents,
  Spreadsheets, Presentations, Archives, Code, Disk Images, Packages,
  and Others, all easily extended via config.
- **Dry-run mode** (`--dry-run`) — preview planned moves without changing target files, logs or history.
- **Recursive mode** (`--recursive`) — scans subdirectories, and is
  structurally prevented from re-scanning its own output folders.
- **No-overwrite moves** — automatic `name_1.ext`, `name_2.ext`
  duplicate resolution, plus a `mv -n` safety net against race
  conditions.
- **Quoted filename handling** — spaces, parentheses, brackets, quotes,
  `&`, `!`, unicode. Iteration uses NUL-delimited `find -print0`, never
  a naive `for f in $(ls ...)`.
- **Hidden files protected by default** — dotfiles/dotdirs are never
  touched unless you explicitly pass `--include-hidden`.
- **Logging** — a human-readable, timestamped log of every action.
- **Undo** (`--undo`) — restores the most recent run from a separate
  machine-readable transaction record, never overwriting on conflict.
- **Configurable** — extension → category mapping, log location, and
  duplicate-resolution limits are all overridable via
  `config/organizer.conf` without editing the script.
- **Tested** — a regression suite covering categorization, duplicates,
  special filenames, dry-run, recursion, hidden files, permission
  errors, symlink safety, config errors, SIGINT interruption, and undo
  with tab/newline filenames, run entirely inside `mktemp` sandboxes.
  Run them with `./tests/test_organizer.sh`.

Installer and uninstaller safety regression tests (run in a disposable, isolated `HOME`):

```bash
bash ./tests/test_installer.sh
```

These tests cover idempotent installation, removal of only the expected symlink, and refusal to overwrite or remove unrelated regular files, live links or dangling links.
- **Static analysis** — the repository workflow runs Bash syntax checks,
  ShellCheck and the regression suite. See the [CI history](https://github.com/Kapilesh-T/Linux-Projects/actions)
  for actual results. ShellCheck is not a runtime dependency.

## Demo

```
$ organizer ~/Downloads --dry-run
DRY RUN — no target files will be modified

photo.jpg                      -> Images/
movie.mp4                      -> Videos/
report.pdf                     -> Documents/
project.zip                    -> Archives/

========== ORGANIZATION COMPLETE ==========

Files scanned:      4
Files planned:        4
Files skipped:      0
Errors:             0

Archives:           1
Documents:          1
Images:             1
Videos:             1

Dry run complete. No target files were modified.
```

## Installation

**Requirements:** GNU/Linux (GNU findutils and coreutils, including `sort -z`); Bash 4.3+ (for associative arrays and namerefs — the
script checks this itself at startup and fails with a clear message on
anything older). No other dependencies; `shellcheck`/`shfmt` are only
needed for development, not for running the tool.

```bash
cd "⚙️ Applied/04- FILE ORGANIZER"
./install.sh
```

No root required — this symlinks `organizer.sh` into `~/.local/bin/organizer`.
See [docs/usage.md](docs/usage.md) for PATH setup details.

To remove it:

```bash
./uninstall.sh
```

## Usage

```bash
organizer.sh TARGET_DIR [OPTIONS]
organizer.sh --undo [TARGET_DIR]
organizer.sh --help
organizer.sh --version
```

```bash
organizer ~/Downloads
organizer ~/Downloads --dry-run
organizer ~/Downloads --recursive --verbose
organizer ~/Downloads --undo
```

Full walkthrough: [docs/usage.md](docs/usage.md)

## CLI Options

| Option | Description |
|---|---|
| `--dry-run` | Show what would happen; modify nothing. |
| `--recursive` | Also scan subdirectories (excludes own output + `logs/`). |
| `--verbose` | Print each file's action as it happens. |
| `--include-hidden` | Also process dotfiles/dotdirs (off by default). |
| `--config PATH` | Use an alternate config file for this run. |
| `--undo` | Restore files moved by the most recent run. |
| `--help` | Show usage help. |
| `--version` | Show version. |

## Supported File Types

| Category | Extensions |
|---|---|
| Images | jpg, jpeg, png, gif, webp, svg, bmp |
| Videos | mp4, mkv, avi, mov, webm, flv |
| Audio | mp3, wav, flac, aac, ogg, m4a |
| Documents | pdf, doc, docx, txt, odt, rtf |
| Spreadsheets | xls, xlsx, csv, ods |
| Presentations | ppt, pptx, odp |
| Archives | zip, tar, gz, bz2, xz, 7z, rar |
| Code | c, cpp, h, hpp, py, js, ts, java, go, rs, php, sh, html, css |
| Disk Images | iso, img |
| Packages | deb, rpm, AppImage |
| Others | anything unrecognized, or no extension |

Multi-extension files (e.g. `archive.tar.gz`) are categorized by their
*last* extension component (`.gz` → Archives) — a deliberate
simplification documented here rather than silent behavior.

## Configuration

`config/organizer.conf` is plain, sourced Bash — no external parser
dependency. Override or extend the category mapping, change the log
directory name, or adjust the duplicate-resolution attempt cap. See
[docs/usage.md](docs/usage.md#configuration) for examples.

**Security note:** a config file is executed Bash, not inert data —
`--config PATH` should only ever point at a file you trust. An explicitly
passed `--config` that's missing or has a syntax error fails the run
immediately (exit `5`) rather than silently falling back to defaults.

## Logging

Each real run creates a unique private log `TARGET_DIR/logs/organizer_<random>.log` (mode 600); dry-run creates no target log or journal:

```
2026-09-09 14:30:12 | MOVE   | /home/user/Downloads/photo.jpg | /home/user/Downloads/Images/photo.jpg | SUCCESS
```

Logs contain paths, actions and status; filenames can themselves be sensitive. Keep logs private.

## Undo / Recovery

`--undo` replays the most recent run's transactions in reverse, using a
separate machine-readable record in `logs/.history/`. It never overwrites
an existing file — a blocked restore is reported as a `CONFLICT`, not
silently skipped or forced. This is intentionally a **single-run** undo,
not a general version-control system — see
[docs/usage.md](docs/usage.md#undo--recovery) for exact semantics and
limitations.

## Testing

```bash
./tests/test_organizer.sh
```

Runs the regression suite inside `mktemp -d` sandboxes — your real files are never
touched, and the sandboxes are cleaned up automatically. The suite prints
its own assertion count and summary. It covers categorization, unknown
extensions, duplicate filenames, special/unicode filenames, dry-run
correctness, invalid directories, recursive mode + anti-self-recursion,
hidden-file protection, non-fatal permission errors, symlink safety
(file, directory, and broken symlinks are never touched), missing/invalid
`--config` handling, SIGINT interruption (reported accurately, no data
loss), and undo (including conflict handling, and filenames containing
embedded tab/newline characters).

## Security / Safety Considerations

This project is part of a cybersecurity portfolio, so secure Bash
practice is treated as a first-class concern, not an afterthought:

- **Input validation** — the target directory is checked for existence,
  directory-ness, and read/write permission before anything else runs.
- **Quoting discipline** — every variable expansion touching a filename
  is double-quoted; no bare `$var` is used where a filename could
  contain spaces, globs, or other shell metacharacters.
- **Safe iteration** — files are discovered and iterated using
  NUL-delimited `find ... -print0`, `LC_ALL=C sort -z` and `read -r -d ''`.
  Sorting discovery bytewise makes processing and duplicate suffix assignment
  deterministic for a fixed directory snapshot. NUL-delimiting handles spaces,
  newlines, unicode — everything except NUL, which can't appear in a
  Unix filename.
- **Quoted file operations** — filenames are never passed through
  `eval`, and are never interpolated into a command string; they're
  always passed as discrete, quoted arguments.
- **No-overwrite file moves** — a pre-move existence check plus `mv -n`
  (`--no-clobber`) as a second layer of defense against a
  check-then-act (TOCTOU) race.
- **Symlink caution** — `find` runs without `-L`, so it never follows
  symlinked directories, and `-type f` never matches a symlink itself
  (file or directory). In practice this means **any symlink inside the
    target directory — to a file, to a directory, or broken — is left
  untouched and never reported**, and a `--recursive` scan can never
  wander outside the target directory tree through one. The test suite
  covers symlinks to a file outside the sandbox, a symlink to a
  directory outside the sandbox, and a broken symlink — none were
  moved, modified, or caused anything outside the target directory to
  be touched.
- **Least privilege** — the tool never requires root, and `install.sh`
  installs into the user's own `~/.local/bin`, not a system directory.
- **Safe logging** — logs record paths and status only, never file
  contents, avoiding accidental disclosure of sensitive data in a log
  file that may be less carefully protected than the files themselves.
- **Bounded loops** — duplicate-filename resolution is capped
  (`MAX_DUPLICATE_ATTEMPTS`) rather than able to loop indefinitely.
- **Log/history injection resistance** — filenames containing a literal
  TAB, NEWLINE, or the human log's own `|` delimiter are escaped before
  being written, so one logical record always occupies exactly one line
  in both the human log and the machine-readable undo history. Without
  this, such a filename could split a record across lines and cause
  `--undo` to misparse it.
- **Safe interruption** — `organizer.sh` traps `SIGINT`/`SIGTERM`
  explicitly: an interrupted run is reported as interrupted (exit `130`
  or `143`), never silently reported as a successful completion. Files
  already moved before the interruption stay correctly moved and
  logged when the journal write succeeds. A crash or write failure between the move and journal append can leave a move unrecorded. A detected failed append now stops the run with exit code 3, reports the source/destination for manual recovery, and does not move subsequent files; an abrupt process or host crash cannot be made transactional by this Bash tool.

Undo rejects `--dry-run` combinations, malformed journals, paths outside the selected target and symlinked path components. It does not authenticate a journal against deliberate same-user tampering. The selected root and existing in-tree parent directories must be user-owned and not group/world-writable; linked target aliases are refused. Only operate in trusted, user-owned directories; do not use concurrently or with elevated privileges. Filesystem races remain possible between checks and moves. A preview does not reserve destinations and cannot guarantee the exact outcome of a later run.

This is a student portfolio project, not production software — see
[Future Improvements](#future-improvements) for known limitations. Run
`./tests/test_organizer.sh` to verify behavior before relying on it.

## Project Structure

```
linux-file-organizer/
├── organizer.sh          # Orchestrator: parses args, wires everything together
├── install.sh             # User-level (no root) installer
├── uninstall.sh           # Removes only what install.sh created
├── lib/
│   ├── categorize.sh       # Extension -> category mapping + lookup
│   ├── fsops.sh             # Safe file discovery + the only move function
│   ├── logging.sh           # Human-readable action log
│   └── history.sh           # Machine-readable transaction log + undo
├── config/
│   └── organizer.conf       # User-overridable settings
├── tests/
│   └── test_organizer.sh    # regression suite, sandboxed with mktemp
├── docs/
│   └── usage.md              # Full usage guide
├── logs/                    # Created per-run; contents gitignored
├── LICENSE
└── .gitignore
```

The `lib/` split keeps each concern small and independently testable.

## Troubleshooting

See [docs/usage.md](docs/usage.md#troubleshooting) for a full table of
common issues and fixes.

## Future Improvements

- Multi-level undo (chain across several runs, not just the latest)
- Parallel processing for very large directories
- An opt-in JSON/machine-readable output mode for scripting
- Optional MIME-type detection (via `file`) as a fallback for files
  with no or a misleading extension
- Packaging (`.deb`) for easier distribution

## License

[MIT](LICENSE)

---

## Maintainer links

[GitHub](https://github.com/Kapilesh-T) · [Portfolio](https://kapilesh-t.github.io/Kapilesh-T/) · [LinkedIn](https://www.linkedin.com/in/kapilesh-t/) · [Google Developer](https://g.dev/kapilesht) · [NVIDIA Developer Forums](https://forums.developer.nvidia.com/u/kapilesh) · [GitLab](https://gitlab.com/tkapilesh2008) · [DEV Community](https://dev.to/kapilesh) · [ORCID](https://orcid.org/0009-0007-7786-8739)
