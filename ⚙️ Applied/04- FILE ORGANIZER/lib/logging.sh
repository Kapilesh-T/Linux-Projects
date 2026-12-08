#!/usr/bin/env bash
# lib/logging.sh
#
# Human-readable, append-only action logging. Deliberately separate from
# lib/history.sh, which writes a machine-readable transaction record for
# --undo. Keeping these separate means the human log's format can change
# freely for readability without ever risking the undo feature.
# shellcheck shell=bash

if [[ -n "${_ORGANIZER_LOGGING_LOADED:-}" ]]; then
    return 0
fi
_ORGANIZER_LOGGING_LOADED=1

ORGANIZER_LOG_FILE=""

# Create private, unique logs. No predictable /tmp fallback.
init_log() {
    local log_dir="$1"
    if [[ ! -e "$log_dir" && ! -L "$log_dir" ]]; then
        (umask 077; mkdir -- "$log_dir") || return 1
    fi
    private_directory "$log_dir" || return 1
    ORGANIZER_LOG_FILE=$(mktemp -- "$log_dir/organizer_XXXXXXXX.log") || return 1
}

# log_action ACTION SRC DEST STATUS [DETAIL]
#
# Appends one line to ORGANIZER_LOG_FILE in the documented format:
#   TIMESTAMP | ACTION | SRC | DEST | STATUS [| DETAIL]
# Does not store file contents or any data beyond paths/status — no
# sensitive information beyond what's already visible in the filesystem
# itself is written to the log.
log_action() {
    local action="$1" src="$2" dest="$3" status="$4" detail="${5:-}"
    local ts

    [[ -z "$ORGANIZER_LOG_FILE" ]] && return 0

    # Bash builtin strftime (no `date` subprocess fork — see
    # escape_for_record_var below for why per-file fork count matters).
    printf -v ts '%(%Y-%m-%d %H:%M:%S)T' -1

    # Escaped so a filename containing a literal TAB or NEWLINE can
    # never split one logical log entry across multiple physical lines
    # (see escape_for_record in lib/fsops.sh for why this matters).
    # The pipe character is escaped too, separately: it's this log's
    # own field delimiter, so a literal " | " inside a filename would
    # otherwise be indistinguishable from an extra field boundary when
    # the line is parsed by splitting on " | ".
    escape_for_record_var src "$src"
    escape_for_record_var dest "$dest"
    escape_for_record_var detail "$detail"
    src="${src//|/\\|}"
    dest="${dest//|/\\|}"
    detail="${detail//|/\\|}"

    if [[ -n "$detail" ]]; then
        printf '%s | %-6s | %s | %s | %s | %s\n' \
            "$ts" "$action" "$src" "$dest" "$status" "$detail" \
            >>"$ORGANIZER_LOG_FILE"
    else
        printf '%s | %-6s | %s | %s | %s\n' \
            "$ts" "$action" "$src" "$dest" "$status" \
            >>"$ORGANIZER_LOG_FILE"
    fi
}
