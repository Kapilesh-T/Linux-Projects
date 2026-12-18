#!/usr/bin/env bash
set -euo pipefail
script="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/password_generator.sh"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
# Exercise the interactive UI with synthetic passwords, never real secrets.
printf '08\nno\nyes\nno\n' | timeout 15 bash "$script" >/dev/null
[[ "$(stat -c %a generated_password.txt)" == 600 ]]
[[ "$(awk '{print length($NF)}' generated_password.txt)" == 8 ]]
rm -- generated_password.txt
printf 'sentinel\n' > protected.txt
ln -s protected.txt generated_password.txt
rc=0
printf '16\nno\nyes\nno\n' | timeout 15 bash "$script" >/dev/null 2>&1 || rc=$?
[[ "$rc" == 1 ]]
[[ "$(cat protected.txt)" == sentinel ]]
[[ -L generated_password.txt ]]
timeout 5 bash "$script" </dev/null >/dev/null
# A stub backend prevents access to the real clipboard.
mkdir -p "$tmp/stub"
printf '#!/bin/sh\nexit 1\n' >"$tmp/stub/xclip"
chmod +x "$tmp/stub/xclip"
rc=0
printf '16\nyes\nno\nno\n' | PATH="$tmp/stub:$PATH" timeout 15 bash "$script" >"$tmp/clipboard.out" 2>&1 || rc=$?
[[ "$rc" == 1 ]]
grep -q 'clipboard copy failed' "$tmp/clipboard.out"
if grep -q 'Password copied to clipboard' "$tmp/clipboard.out"; then
    echo 'Incorrect clipboard success message' >&2
    exit 1
fi
rm -- generated_password.txt
for length in 4 128; do
    printf '%s\nno\nyes\nno\n' "$length" | timeout 15 bash "$script" >/dev/null 2>&1
    password="$(awk '{print $NF}' generated_password.txt)"
    [[ "${#password}" == "$length" ]]
    [[ "$password" =~ [A-Z] && "$password" =~ [a-z] && "$password" =~ [0-9] && "$password" =~ [^A-Za-z0-9] ]]
    rm -- generated_password.txt
done
printf '#!/bin/sh\nexit 1\n' >"$tmp/stub/shuf"
chmod +x "$tmp/stub/shuf"
rc=0
printf '16\nno\nyes\nno\n' | PATH="$tmp/stub:$PATH" timeout 15 bash "$script" >"$tmp/random.out" 2>&1 || rc=$?
[[ "$rc" == 1 && ! -e generated_password.txt ]]
grep -q 'random password generation failed' "$tmp/random.out"
# Reject invalid lengths, then accept a valid length.
printf 'abc\n3\n129\n16\nno\nno\nno\n' | timeout 15 bash "$script" >"$tmp/invalid.out"
grep -q 'not a valid number' "$tmp/invalid.out"
grep -q 'Minimum password length' "$tmp/invalid.out"
grep -q 'Maximum password length' "$tmp/invalid.out"
# EOF at each interactive prompt must terminate without saving.
for input in '16\n' '16\nno\n' '16\nno\nno\n'; do
    printf '%b' "$input" | timeout 15 bash "$script" >/dev/null
    [[ ! -e generated_password.txt ]]
done
# Simulate destination replacement while the save prompt is open.
for mode in 1 2; do
    printf 'original\n' > generated_password.txt
    rc=0
    {
        printf '16\nno\nyes\n'
        for ((i=0; i<100; i++)); do
            if grep -q 'Your choice (1/2/3)' "$tmp/swap.out"; then break; fi
            sleep 0.05
        done
        grep -q 'Your choice (1/2/3)' "$tmp/swap.out" || exit 2
        rm -- generated_password.txt
        ln -s protected.txt generated_password.txt
        printf '%s\nno\n' "$mode"
    } | timeout 15 bash "$script" >"$tmp/swap.out" 2>&1 || rc=$?
    [[ "$rc" == 1 ]]
    grep -q 'password output changed or is unsafe' "$tmp/swap.out"
    [[ "$(cat protected.txt)" == sentinel ]]
    [[ -L generated_password.txt ]]
    rm -- generated_password.txt
done
# Validate each emitted character against the documented alphabet.
# Do not use statistical pass/fail thresholds for cryptographic randomness.
alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()_=+[]{}|;:,.<>?-'
for ((sample=0; sample<12; sample++)); do
    printf '128\nno\nyes\nno\n' | timeout 15 bash "$script" >/dev/null 2>&1
    password="$(awk '{print $NF}' generated_password.txt)"
    [[ "${#password}" == 128 ]]
    for ((index=0; index<${#password}; index++)); do
        [[ "$alphabet" == *"${password:index:1}"* ]]
    done
    rm -- generated_password.txt
done
echo 'Password generator regression checks passed.'

