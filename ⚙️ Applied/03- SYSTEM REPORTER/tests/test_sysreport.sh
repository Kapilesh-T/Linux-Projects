#!/usr/bin/env bash
# Run only with synthetic output files and no external connectivity probe.
set -euo pipefail
script="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)/sysreport.sh"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

bash "$script" -h >"$tmp/help"
grep -q 'offline mode' "$tmp/help"
for option in -z -o unexpected; do
    rc=0
    bash "$script" "$option" >/dev/null 2>&1 || rc=$?
    [[ "$rc" == 1 ]]
done
bash "$script" -n -o "$tmp/report" >/dev/null
[[ "$(stat -c %a "$tmp/report")" == 600 ]]
grep -q 'External probe skipped' "$tmp/report"
grep -q 'SYSTEM INFORMATION REPORT' "$tmp/report"
printf 'sentinel\n' >"$tmp/existing"
ln -s "$tmp/existing" "$tmp/link"
for target in "$tmp/existing" "$tmp/link" "$tmp/missing/report"; do
    rc=0
    bash "$script" -n -o "$target" >/dev/null 2>&1 || rc=$?
    [[ "$rc" == 1 ]]
done
[[ "$(cat "$tmp/existing")" == sentinel && -L "$tmp/link" ]]
[[ -z "$(find "$tmp" -maxdepth 1 -name '.sysreport.*' -print)" ]]
echo 'System Reporter regression checks passed.'
