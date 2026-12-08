#!/usr/bin/env bash
# lib/history.sh
#
# Machine-readable transaction records and the --undo mechanism.
#
# Honesty about scope (documented in README too): this is a *single-run*
# undo, not a general version-control system. It replays the most recent
# run's transactions in reverse and refuses (rather than overwrites) on
# any conflict. It does not chain across multiple runs.
# shellcheck shell=bash

if [[ -n "${_ORGANIZER_HISTORY_LOADED:-}" ]]; then
    return 0
fi
_ORGANIZER_HISTORY_LOADED=1

ORGANIZER_HISTORY_DIR=""
ORGANIZER_HISTORY_FILE=""

# Initialize a unique private journal and replace LATEST atomically.
init_history() {
    local log_dir="$1" pointer_tmp pointer
    ORGANIZER_HISTORY_DIR="${log_dir}/.history"
    if [[ ! -e "$ORGANIZER_HISTORY_DIR" && ! -L "$ORGANIZER_HISTORY_DIR" ]]; then
        (umask 077; mkdir -- "$ORGANIZER_HISTORY_DIR") || return 1
    fi
    private_directory "$ORGANIZER_HISTORY_DIR" || return 1
    pointer="${ORGANIZER_HISTORY_DIR}/LATEST"
    if [[ -e "$pointer" || -L "$pointer" ]]; then
        private_regular "$pointer" || return 1
    fi
    ORGANIZER_HISTORY_FILE=$(mktemp -- "${ORGANIZER_HISTORY_DIR}/run_XXXXXXXX.tsv") || return 1
    pointer_tmp=$(mktemp -- "${ORGANIZER_HISTORY_DIR}/.latest_XXXXXXXX") || return 1
    if ! printf '%s\n' "$ORGANIZER_HISTORY_FILE" > "$pointer_tmp" ||
       ! mv -fT -- "$pointer_tmp" "$pointer"; then
        rm -f -- "$pointer_tmp"
        return 1
    fi
}

# record_transaction SRC DEST
#
# Appends one successful move to this run's transaction file. Only ever
# called for moves that actually succeeded (never for dry-run or failed
# moves) — the history file is a record of real, undoable state changes.
record_transaction() {
    local src="$1" dest="$2"
    local ts esrc edest
    [[ -z "$ORGANIZER_HISTORY_FILE" ]] && return 0
    # Escaped so a filename containing a literal TAB or NEWLINE can
    # never split one logical transaction across multiple physical
    # lines or extra TSV fields — see escape_for_record in
    # lib/fsops.sh. This is the critical path: an unescaped record
    # here would cause undo_last_run() to misparse src/dest and
    # either fail to restore the file or, in principle, pair the
    # wrong src with the wrong dest.
    #
    # Uses the _var / builtin-strftime variants (no subshell forks) —
    # this runs once per moved file, so fork count matters at scale.
    escape_for_record_var esrc "$src"
    escape_for_record_var edest "$dest"
    printf -v ts '%(%Y-%m-%d %H:%M:%S)T' -1
    printf '%s\t%s\t%s\n' "$esrc" "$edest" "$ts" >>"$ORGANIZER_HISTORY_FILE"
}

# Validate every record before moving any files. A history file is not
# an authority to access paths outside the selected target.
undo_path_allowed() {
    local path=$1 root=$2 logs=$3
    [[ "$path" == "$root/"* && "$path" != "$root/" &&
       "$path" != "$logs" && "$path" != "$logs/"* ]] &&
        canonical_path "$path"
}

undo_last_run() {
    local log_dir=$1 root=$2 history_dir latest_pointer run_file line
    local encoded_src encoded_dest rest timestamp src dest encoded i
    local timestamp_pattern='^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
    local -i restored=0 conflicts=0 missing=0
    local -a sources=() destinations=()

    history_dir="$log_dir/.history"
    latest_pointer="$history_dir/LATEST"
    if ! private_directory "$log_dir" || ! private_directory "$history_dir" ||
       ! private_regular "$latest_pointer"; then
        echo "error: no safe previous run found to undo" >&2
        return 1
    fi
    run_file="$(<"$latest_pointer")"
    if [[ "$run_file" != "$history_dir"/run_*.tsv || "${run_file%/*}" != "$history_dir" ]] ||
       ! private_regular "$run_file"; then
        echo "error: unsafe history pointer" >&2
        return 1
    fi

    while IFS= read -r line || [[ -n "$line" ]]; do
        if [[ "$line" != ** ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_src=${line%%$'	'*}
        rest=${line#*$'	'}
        if [[ "$rest" != *$'	'* ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_dest=${rest%%$'	'*}
        timestamp=${rest#*$'	'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '\nUndo complete: %s restored, %s conflicts/failures, %s missing.\n' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'* ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_src=${line%%*}
        rest=${line#*$'	'}
        if [[ "$rest" != *$'	'* ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_dest=${rest%%$'	'*}
        timestamp=${rest#*$'	'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'*}
        rest=${line#*}
        if [[ "$rest" != *$'	'* ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_dest=${rest%%$'	'*}
        timestamp=${rest#*$'	'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'}
        if [[ "$rest" != ** ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_dest=${rest%%$'	'*}
        timestamp=${rest#*$'	'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'* ]]; then
            echo "error: malformed history record" >&2
            return 1
        fi
        encoded_dest=${rest%%*}
        timestamp=${rest#*$'	'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'*}
        timestamp=${rest#*}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
\t'}
        if [[ -z "$encoded_src" || -z "$encoded_dest" ||
              ! "$timestamp" =~ $timestamp_pattern ]]; then
            echo "error: malformed history fields" >&2
            return 1
        fi
        # Decode without command substitution (which strips trailing newlines).
        printf -v src '%b' "$encoded_src"
        printf -v dest '%b' "$encoded_dest"
        escape_for_record_var encoded "$src"
        if [[ "$encoded" != "$encoded_src" ]]; then
            echo "error: invalid history path encoding" >&2
            return 1
        fi
        escape_for_record_var encoded "$dest"
        if [[ "$encoded" != "$encoded_dest" || "$src" == "$dest" ]] ||
           ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "error: unsafe history path; refusing undo" >&2
            return 1
        fi
        sources+=("$src")
        destinations+=("$dest")
    done < "$run_file"

    echo "Undoing run: $run_file"
    for ((i = ${#sources[@]} - 1; i >= 0; i--)); do
        src=${sources[i]}
        dest=${destinations[i]}
        if ! undo_path_allowed "$src" "$root" "$log_dir" ||
           ! undo_path_allowed "$dest" "$root" "$log_dir"; then
            echo "  CONFLICT: path changed since validation" >&2
            conflicts=$((conflicts + 1))
            continue
        fi
        if [[ ! -f "$dest" || -L "$dest" ]]; then
            echo "  MISSING OR UNSAFE: $dest"
            missing=$((missing + 1))
            continue
        fi
        if [[ -e "$src" || -L "$src" ]]; then
            echo "  CONFLICT: $src already exists"
            conflicts=$((conflicts + 1))
            continue
        fi
        if mkdir -p -- "${src%/*}" &&
           undo_path_allowed "$src" "$root" "$log_dir" &&
           undo_path_allowed "$dest" "$root" "$log_dir" &&
           mv -nT -- "$dest" "$src" && [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "  RESTORED: $dest -> $src"
            restored=$((restored + 1))
        else
            echo "  FAILED: $dest -> $src"
            conflicts=$((conflicts + 1))
        fi
    done
    printf '
Undo complete: %s restored, %s conflicts/failures, %s missing.
' "$restored" "$conflicts" "$missing"
    (( conflicts == 0 && missing == 0 ))
}
