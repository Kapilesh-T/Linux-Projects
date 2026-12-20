#!/usr/bin/env bash
# lib/fsops.sh
#
# Safe filesystem operations: discovering files to organize and moving
# them without ever overwriting an existing file. This is the
# safety-critical part of the project.
# shellcheck shell=bash
#
# File-wide: SAFE_MOVE_SRC / SAFE_MOVE_DEST / SAFE_MOVE_REASON below
# are set here and read by organizer.sh after calling safe_move() —
# ShellCheck can't see that cross-file usage when analyzing this file
# in isolation, so SC2034 ("appears unused") is a false positive for
# all three at every assignment site in this file.
# shellcheck disable=SC2034

if [[ -n "${_ORGANIZER_FSOPS_LOADED:-}" ]]; then
    return 0
fi
_ORGANIZER_FSOPS_LOADED=1

# discover_files TARGET_DIR RECURSIVE(0|1) INCLUDE_HIDDEN(0|1)
#
# Prints NUL-separated paths of files to process, one per invocation of
# the caller's read loop. Deliberately NUL-delimited (not newline) so
# filenames containing spaces, tabs, or even embedded newlines are
# handled correctly — newline-delimited output is the classic Bash
# file-listing bug (`for f in $(find ...)`) and is not used anywhere in
# this project.
#
# Discovery is sorted bytewise (C locale), still NUL-delimited, so duplicate
# suffix assignment and journal order do not depend on filesystem traversal.
#
# Excludes:
#   - hidden files/dirs (dotfiles), unless INCLUDE_HIDDEN=1
#   - this tool's own category output directories (Images/, Videos/,
#     ... see categorize.sh:all_category_names) and the logs/ directory,
#     so a --recursive run can never re-organize its own output and
#     loop forever.
discover_files() {
    local target_dir="$1" recursive="$2" include_hidden="$3"
    local -a prune_args=() hidden_args=() depth_args=()
    local cat relative
    while IFS= read -r cat; do
        prune_args+=(-path "./$cat" -prune -o)
    done < <(all_category_names)
    prune_args+=(-path "./${LOG_DIR_NAME:-logs}" -prune -o)
    if [[ "$include_hidden" -ne 1 ]]; then
        hidden_args=(-not -path '*/.*')
    fi
    if [[ "$recursive" -ne 1 ]]; then
        depth_args=(-maxdepth 1)
    fi
    # Relative find patterns avoid interpreting target-directory names as globs.
    (cd -- "$target_dir" &&
        find . "${depth_args[@]}" "${prune_args[@]}" \
            -type f "${hidden_args[@]}" -print0) |
        LC_ALL=C sort -z |
        while IFS= read -r -d '' relative; do
            printf '%s/%s\0' "$target_dir" "${relative#./}"
        done
}

# unique_destination DEST_DIR FILENAME
#
# Prints a NUL-terminated path inside DEST_DIR that does not exist, based on
# FILENAME. If DEST_DIR/FILENAME is free, prints it unchanged. Otherwise
# tries FILENAME with _1, _2, ... inserted before the extension until a
# free name is found (photo.jpg -> photo_1.jpg -> photo_2.jpg ...).
#
# The loop is bounded (MAX_DUPLICATE_ATTEMPTS) so a pathological
# directory full of pre-existing "name_N.ext" files cannot spin forever.
unique_destination() {
    local dest_dir="$1" filename="$2"
    local stem ext candidate attempt=0
    local -i max_attempts="${MAX_DUPLICATE_ATTEMPTS:-9999}"

    if [[ "$filename" == *.* && "$filename" != .* ]]; then
        stem="${filename%.*}"
        ext=".${filename##*.}"
    else
        stem="$filename"
        ext=""
    fi

    candidate="$dest_dir/$filename"
    while [[ -e "$candidate" || -L "$candidate" ]]; do
        attempt=$((attempt + 1))
        if ((attempt > max_attempts)); then
            return 1
        fi
        candidate="$dest_dir/${stem}_${attempt}${ext}"
    done

    printf '%s\0' "$candidate"
}

# escape_for_record TEXT
#
# Encodes TEXT so it always occupies exactly one line in a persisted
# log/history record, regardless of embedded TAB or NEWLINE characters
# in a filename (both are legal in Unix filenames). Without this, a
# filename containing a real tab or newline would split a single
# logical log/history entry across multiple physical lines, corrupting
# the field structure that both the human log and --undo's TSV parser
# depend on — a real "log injection" risk, not just a cosmetic one.
#
# Backslash is escaped FIRST so the scheme is unambiguous to reverse:
# after this step, every backslash in the output is guaranteed to be
# part of one of exactly three two-character tokens (\\, \t, \n), never
# a stray single backslash — see unescape_from_record.
escape_for_record() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//$'\t'/\\t}"
    s="${s//$'\n'/\\n}"
    printf '%s' "$s"
}

# escape_for_record_var VARNAME TEXT
#
# Same encoding as escape_for_record, but writes the result directly
# into the variable named VARNAME via `printf -v` instead of returning
# it on stdout. Performance matters here: logging and history run once
# per file, and `x="$(escape_for_record "$y")"` forks a subshell every
# call, which is the dominant cost on directories with thousands of
# files. This variant does the same work with no subshell fork.
escape_for_record_var() {
    local -n _out="$1"
    local s="$2"
    s="${s//\\/\\\\}"
    s="${s//$'\t'/\\t}"
    s="${s//$'\n'/\\n}"
    _out="$s"
}

# unescape_from_record TEXT
#
# Reverses escape_for_record. `printf '%b'` decodes exactly the \\, \t,
# \n sequences we ever produce (and nothing else, since escape_for_record
# never emits any other backslash sequence), so this round-trips exactly.
unescape_from_record() {
    printf '%b' "$1"
}

# Refuse linked or lexically noncanonical paths. This is a precheck, not
# a guarantee against concurrent filesystem changes by another process.
canonical_path() {
    local resolved
    IFS= read -r -d '' resolved < <(realpath -zm -- "$1") &&
        [[ "$resolved" == "$1" ]]
}

private_directory() {
    local mode
    [[ -d "$1" && ! -L "$1" && -O "$1" ]] || return 1
    canonical_path "$1" || return 1
    mode=$(stat -c %a -- "$1") || return 1
    [[ "$mode" =~ ^[0-7]{3,4}$ ]] && (( (8#$mode & 0022) == 0 ))
}

# Every existing parent from a file to the selected root must be private.
# Missing parents are allowed for undo; they are checked again after creation.
private_tree_parents() {
    local path="$1" root="$2" parent
    [[ "$path" == "$root/"* ]] || return 1
    parent="${path%/*}"
    while [[ "$parent" != "$root" ]]; do
        if [[ -e "$parent" || -L "$parent" ]]; then
            private_directory "$parent" || return 1
        fi
        parent="${parent%/*}"
    done
    private_directory "$root"
}

private_regular() {
    local mode links
    [[ -f "$1" && ! -L "$1" && -O "$1" ]] || return 1
    canonical_path "$1" || return 1
    mode=$(stat -c %a -- "$1") || return 1
    links=$(stat -c %h -- "$1") || return 1
    [[ "$links" == 1 && "$mode" =~ ^[0-7]{3,4}$ ]] &&
        (( (8#$mode & 0022) == 0 ))
}

# safe_move SRC DEST_DIR DRY_RUN(0|1)
#
# The ONLY function in this project permitted to move a file. Centralizing
# the operation here means every safety property (no-overwrite, quoting,
# logging hook) is enforced in exactly one place.
#
# Communicates its result via the SAFE_MOVE_SRC / SAFE_MOVE_DEST /
# SAFE_MOVE_REASON globals rather than a delimited string on stdout.
# A delimiter-based encoding (for example "STATUS<TAB>SRC<TAB>DEST")
# would be ambiguous for filenames that themselves contain a literal
# tab or newline, because a reader can't tell a real field separator
# from one inside a path. Globals avoid the problem entirely — no
# delimiter, no parsing, no collision.
#
# Returns 0 on success (or a successful dry-run simulation), non-zero
# on failure. Callers (organizer.sh) are responsible for logging the
# result and continuing to the next file — a single failed file must
# never abort the whole run.
# SAFE_MOVE_SRC / SAFE_MOVE_DEST / SAFE_MOVE_REASON are the current
# result of the most recent safe_move() call (see file header).
SAFE_MOVE_SRC=""
SAFE_MOVE_DEST=""
SAFE_MOVE_REASON=""

safe_move() {
    local src="$1" dest_dir="$2" dry_run="$3"
    local filename dest

    SAFE_MOVE_SRC="$src"
    SAFE_MOVE_DEST=""
    SAFE_MOVE_REASON=""

    filename="${src##*/}"

    if [[ ! -f "$src" || -L "$src" ]] || ! canonical_path "$src" ||
       ! private_tree_parents "$src" "${dest_dir%/*}"; then
        SAFE_MOVE_REASON="unsafe source file $src"
        return 1
    fi

    if ! canonical_path "$dest_dir" ||
       [[ -L "$dest_dir" || ( -e "$dest_dir" && ! -d "$dest_dir" ) ]]; then
        SAFE_MOVE_REASON="unsafe destination directory $dest_dir"
        return 1
    fi

    # Apply the same existing-directory safety policy in previews and real runs.
    if [[ -e "$dest_dir" ]] && ! private_directory "$dest_dir"; then
        SAFE_MOVE_REASON="unsafe destination directory $dest_dir"
        return 1
    fi

    if [[ ! -e "$dest_dir" ]]; then
        if [[ "$dry_run" -eq 1 ]]; then
            : # Simulate directory creation; nothing to do in dry-run.
        # Explicit private permissions prevent a permissive caller umask
        # from creating a directory that our own safety check rejects.
        elif ! (umask 077; mkdir -p -- "$dest_dir") 2>/dev/null; then
            SAFE_MOVE_REASON="could not create destination dir $dest_dir"
            return 1
        fi
    fi

    if ! IFS= read -r -d '' dest < <(unique_destination "$dest_dir" "$filename"); then
        SAFE_MOVE_REASON="too many name collisions in $dest_dir"
        return 1
    fi
    SAFE_MOVE_DEST="$dest"

    if [[ "$dry_run" -eq 1 ]]; then
        return 0
    fi

    # Recheck after directory creation and collision selection. This narrows
    # the race window but does not make path-based operations atomic.
    if ! private_directory "$dest_dir" || ! canonical_path "$src" ||
       ! private_tree_parents "$src" "${dest_dir%/*}" ||
       [[ ! -f "$src" || -L "$src" ]]; then
        SAFE_MOVE_REASON="source or destination changed or is unsafe"
        return 1
    fi

    # -n (--no-clobber) is a second layer of defense against a
    # TOCTOU race between unique_destination()'s check and this mv:
    # if something else creates the destination in that tiny window,
    # mv -n refuses instead of overwriting, and we treat that as a
    # normal, loggable failure rather than a crash.
    if mv -nT -- "$src" "$dest" 2>/dev/null && [[ ! -e "$src" && ! -L "$src" ]]; then
        return 0
    else
        SAFE_MOVE_REASON="mv failed (permissions or race condition)"
        return 1
    fi
}
