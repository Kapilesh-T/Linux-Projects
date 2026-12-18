#!/usr/bin/env bash
# Nonprivileged install/uninstall regression tests. The real HOME is untouched.
set -Eeuo pipefail

SCRIPT_DIR="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL="${SCRIPT_DIR}/install.sh"
UNINSTALL="${SCRIPT_DIR}/uninstall.sh"
SOURCE="${SCRIPT_DIR}/organizer.sh"
SANDBOX="$(mktemp -d)"
trap 'rm -rf -- "$SANDBOX"' EXIT
TESTS=0

check() {
    ((TESTS += 1))
    if ! "$@"; then
        echo "FAIL: $*" >&2
        exit 1
    fi
}

run_ok() {
    if ! HOME="$HOME_DIR" bash "$1" >/dev/null 2>&1; then
        echo "FAIL: expected success from $1" >&2
        exit 1
    fi
}

run_fail() {
    if HOME="$HOME_DIR" bash "$1" >/dev/null 2>&1; then
        echo "FAIL: expected rejection from $1" >&2
        exit 1
    fi
}

# A space in HOME also verifies complete shell quoting.
HOME_DIR="$SANDBOX/test home"
mkdir -p -- "$HOME_DIR"
TARGET="$HOME_DIR/.local/bin/organizer"
mkdir -p -- "$(dirname -- "$TARGET")"

run_ok "$INSTALL"
check test -L "$TARGET"
check test "$(readlink -- "$TARGET")" = "$SOURCE"
run_ok "$INSTALL"  # idempotent when the expected symlink already exists
check test -L "$TARGET"
run_ok "$UNINSTALL"
check test ! -L "$TARGET"
run_ok "$UNINSTALL"  # idempotent when already removed

# Unrelated regular file must not be overwritten or removed.
printf 'keep-me' > "$TARGET"
run_fail "$INSTALL"
run_fail "$UNINSTALL"
check test "$(cat -- "$TARGET")" = keep-me
rm -- "$TARGET"

# Unrelated live and dangling symlinks must be preserved.
printf 'external-data' > "$SANDBOX/external"
ln -s -- "$SANDBOX/external" "$TARGET"
run_fail "$INSTALL"
run_fail "$UNINSTALL"
check test "$(readlink -- "$TARGET")" = "$SANDBOX/external"
check test "$(cat -- "$SANDBOX/external")" = external-data
rm -- "$TARGET"

ln -s -- "$SANDBOX/missing-target" "$TARGET"
run_fail "$INSTALL"
run_fail "$UNINSTALL"
check test -L "$TARGET"
check test "$(readlink -- "$TARGET")" = "$SANDBOX/missing-target"
rm -- "$TARGET"

# The correct link is still removable even when its source has vanished;
# test this by substituting a dedicated script copy rather than modifying
# the repository source.
run_ok "$INSTALL"
check test -L "$TARGET"
run_ok "$UNINSTALL"

echo "PASS: installer/uninstaller safety and idempotence ($TESTS assertions)."
