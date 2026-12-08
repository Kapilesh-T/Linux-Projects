#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
# shellcheck source=bin/usergroup.sh
source bin/usergroup.sh
passed=0
failed=0
check() {
  local label=$1 expected=$2 needle=$3 output rc=0; shift 3
  output=$("$@" 2>&1) || rc=$?
  if [[ "$rc" == "$expected" && "$output" == *"$needle"* ]]; then
    printf 'PASS %s\n' "$label"; passed=$((passed+1))
  else
    printf 'FAIL %s: expected status %s and %s; got %s: %s\n' "$label" "$expected" "$needle" "$rc" "$output"; failed=$((failed+1))
  fi
}
# Live read-only smoke checks. No real administrative changes.
check 'syntax' 0 '' bash -n bin/usergroup.sh
check 'help' 0 'Usage:' bash bin/usergroup.sh --help
check 'live user list' 0 'UID' bash bin/usergroup.sh list-users
check 'live group list' 0 'GID' bash bin/usergroup.sh list-groups
check 'live root inspection' 0 'UID: 0' bash bin/usergroup.sh inspect root
check 'live audit' 0 'UID 0 accounts:' bash bin/usergroup.sh audit
check 'unknown command' 1 'Unknown command' bash bin/usergroup.sh unknown
check 'extra arguments' 1 'Expected 0' bash bin/usergroup.sh audit extra
check 'reject apply without command' 1 '--apply is only' bash bin/usergroup.sh --apply
check 'reject apply with help' 1 '--apply is only' bash bin/usergroup.sh --apply --help
check 'reject apply with audit' 1 '--apply is only' bash bin/usergroup.sh --apply audit
check 'reject option injection' 1 'Invalid lab name' bash bin/usergroup.sh create-group --force
check 'reject shell metacharacters' 1 'Invalid lab name' bash bin/usergroup.sh create-group 'lab-a;whoami'
check 'reject root' 1 'Invalid lab name' bash bin/usergroup.sh delete-user root
check 'reject privileged group' 1 'Invalid lab name' bash bin/usergroup.sh add-member lab-alice sudo
# Synthetic NSS data is independent of the fixture account files.
account_dir="$PWD/tests/fixtures"
login_defs="$account_dir/login.defs"
fixture_users=$(cat "$account_dir/passwd")
fixture_users+=$'\nlab-remote:x:1502:1500::/home/lab-remote:/usr/sbin/nologin'
fixture_groups=$(cat "$account_dir/group")
lookup() {
  local data
  case "$1" in passwd) data=$fixture_users;; group) data=$fixture_groups;; *) return 3;; esac
  if [[ $# == 1 ]]; then printf '%s\n' "$data"; return 0; fi
  [[ "$2" != lab-broken ]] || return 3
  awk -F: -v key="$2" '$1==key || $3==key {print;found=1;exit} END{if(!found)exit 2}' <<< "$data"
}
check 'new group plan' 0 'groupadd lab-new' main create-group lab-new
check 'existing group denied' 1 'already exists' main create-group lab-base
check 'lookup failure is fail closed' 1 'Lookup failed' main create-group lab-broken
check 'new user plan' 0 'useradd -M -N -g lab-base' main create-user lab-new lab-base
check 'existing user denied' 1 'already exists' main create-user lab-alice lab-base
check 'missing group denied' 1 'Group not found' main create-user lab-new lab-absent
check 'low GID denied' 1 'Protected group' main create-user lab-new lab-low
check 'add member plan' 0 'gpasswd -a lab-alice lab-empty' main add-member lab-alice lab-empty
check 'remove member plan' 0 'gpasswd -d lab-alice lab-team' main remove-member lab-alice lab-team
check 'primary membership denied' 1 'Target is the primary group' main remove-member lab-alice lab-base
check 'primary group deletion denied' 1 'primary group' main delete-group lab-base
check 'nonempty group deletion denied' 1 'supplementary members' main delete-group lab-team
check 'empty group deletion plan' 0 'groupdel lab-empty' main delete-group lab-empty
check 'user deletion plan' 0 'userdel lab-clean' main delete-user lab-clean
check 'delete member refused' 1 'still has local supplementary memberships' main delete-user lab-alice
check 'low UID denied' 1 'Protected user' main delete-user lab-system
check 'interactive shell user denied' 1 'nologin shell' main delete-user lab-login
check 'remote user denied' 1 'not local' main delete-user lab-remote
check 'reject ambiguous UID' 1 'Ambiguous or missing passwd ID' main delete-user lab-dupe
check 'reject ambiguous GID' 1 'Ambiguous or missing group ID' main delete-group lab-giddup
check 'reject new user in ambiguous group' 1 'Ambiguous or missing group ID' main create-user lab-new lab-giddup
check 'explicit password lock' 0 "-p \\! lab-new" main create-user lab-new lab-base
check 'duplicate UID detected' 0 '1510: lab-dupe lab-dupe2' main audit
check 'duplicate GID detected' 0 '1512: lab-giddup lab-giddup2' main audit
check 'already supplementary member' 1 'already a supplementary member' main add-member lab-alice lab-team
check 'not a supplementary member' 1 'not a removable supplementary member' main remove-member lab-alice lab-empty
check 'missing user' 1 'User not found' main remove-member lab-missing lab-team
check 'missing target group' 1 'Group not found' main remove-member lab-alice lab-missing
check 'invalid user name' 1 'Invalid lab name' main create-user 'lab-Upper' lab-base
check 'invalid group name' 1 'Invalid lab name' main create-user lab-new lab-Upper
check 'empty username' 1 'Invalid lab name' main create-user '' lab-base
check 'empty command' 1 'Unknown command' main ''
check 'missing argument' 1 'Expected 2' main remove-member lab-alice
check 'trailing hyphen' 1 'Invalid lab name' main create-group lab-a-
check 'internal hyphen' 0 'groupadd lab-a-b' main create-group lab-a-b
check 'minimum length' 0 'groupadd lab-a' main create-group lab-a
check 'maximum length' 0 'groupadd' main create-group "lab-$(printf '%027d' 0)"
check 'too long' 1 'Invalid lab name' main create-group "lab-$(printf '%028d' 0)"
# Deliberately pass literal shell syntax to verify that it is rejected.
# shellcheck disable=SC2016
check 'substitution string' 1 'Invalid lab name' main create-group 'lab-$(id)'
check 'unexpected option' 1 'Expected 1' main create-group lab-new --apply
check 'same-name group refusal' 1 'already exists' main create-user lab-team lab-base
check 'no supplementary defaults' 0 "-G ''" main create-user lab-new lab-base
check 'fixture valid user' 0 'lab-alice:x:1500:1500' local_record passwd lab-alice
check 'fixture valid group' 0 'lab-team:x:1501:lab-alice' local_record group lab-team
check 'fixture missing user' 1 'not local' local_record passwd lab-missing
check 'fixture missing group' 1 'not local' local_record group lab-missing
check 'fixture UID_MIN' 0 '1000' minimum_id UID_MIN
check 'fixture GID_MIN' 0 '1000' minimum_id GID_MIN
# Alter only temporary synthetic files; actual parser remains in use.
fixture_copy=$(mktemp -d)
trap 'rm -rf -- "$fixture_copy"' EXIT
cp "$account_dir/"{passwd,group,login.defs} "$fixture_copy/"
account_dir=$fixture_copy
login_defs=$fixture_copy/login.defs
printf '%s\n' 'lab-alice:x:1500:1500::/nonexistent:/usr/sbin/nologin' >> "$account_dir/passwd"
check 'duplicate local user' 1 'Duplicate local records' local_record passwd lab-alice
check 'duplicate user refused through main' 1 'Duplicate local records' main delete-user lab-alice
printf '%s\n' 'lab-team:x:1501:' >> "$account_dir/group"
check 'duplicate local group' 1 'Duplicate local records' local_record group lab-team
printf '%s\n' 'lab-invalid:x:1+2:1500::/none:/usr/sbin/nologin' 'lab-short:x:1505' >> "$account_dir/passwd"
check 'malformed numeric user' 1 'Malformed local' local_record passwd lab-invalid
check 'malformed short user' 1 'Malformed local' local_record passwd lab-short
printf '%s\n' 'lab-invalid:x:08:' 'lab-big:x:4294967295:' 'lab-short:x:1505' >> "$account_dir/group"
check 'malformed group ID' 1 'Malformed local' local_record group lab-invalid
check 'out of range ID' 1 'Malformed local' local_record group lab-big
check 'malformed group field count' 1 'Malformed local' local_record group lab-short
printf '%s\n' 'lab-badlist:x:1700:lab-alice,,lab-clean' >> "$account_dir/group"
check 'malformed member list' 1 'Malformed local' local_record group lab-badlist
cp tests/fixtures/{passwd,group} "$account_dir/"
printf '%s\n' 'lab-hidden:x:01500:1500::/none:/usr/sbin/nologin' >> "$account_dir/passwd"
check 'hidden local numeric alias' 1 'Ambiguous or missing passwd ID' main delete-user lab-alice
printf '%s\n' 'lab-hidden:x:01502:' >> "$account_dir/group"
check 'hidden local duplicate GID' 1 'Ambiguous or missing group ID' main delete-group lab-empty
check 'hidden name creation refused' 1 'Local group entry already exists' main create-group lab-hidden
printf '%s\n' 'UID_MIN 1000' 'UID_MIN 2000' 'GID_MIN 1000' > "$login_defs"
check 'duplicate minimum' 1 'Invalid, duplicate or missing UID_MIN' minimum_id UID_MIN
printf '%s\n' 'UID_MIN 1+2' 'GID_MIN 0' > "$login_defs"
check 'malformed minimum' 1 'Invalid, duplicate or missing UID_MIN' minimum_id UID_MIN
check 'zero minimum' 1 'Invalid, duplicate or missing GID_MIN' minimum_id GID_MIN
printf '%s\n' '# UID_MIN 1000' 'GID_MIN 1000 # valid comment' > "$login_defs"
check 'missing minimum' 1 'Invalid, duplicate or missing UID_MIN' minimum_id UID_MIN
check 'comment after minimum' 0 '1000' minimum_id GID_MIN
printf '%s\n' 'UID_MIN 1000 trailing' > "$login_defs"
check 'unexpected trailing minimum text' 1 'Invalid, duplicate or missing UID_MIN' minimum_id UID_MIN
rm "$login_defs"
check 'missing configuration file' 1 'Cannot read login.defs' minimum_id UID_MIN
rm "$account_dir/group"
check 'missing local database' 1 'Cannot read local group database' local_record group lab-team
# Hidden local primary group usage must block deletion even if NSS omits it.
cp tests/fixtures/{passwd,group} "$account_dir/"
cp tests/fixtures/login.defs "$account_dir/"
printf '%s\n' 'lab-hidden:x:1600:1502::/none:/usr/sbin/nologin' >> "$account_dir/passwd"
check 'hidden local primary group use' 1 'primary group' main delete-group lab-empty
check 'missing executable fails even in dry-run' 1 'Required command unavailable' run_change 0 no-such-linux05-command
check 'group name collides with user' 1 'already exists' main create-group lab-clean
# A mock mutation checks execution argument forwarding and failure handling.
# Only a shell function is called; no account files are written.
mock_change() { printf 'MOCK %s\n' "$*"; }
mock_failure() { return 7; }
check 'dry-run does not invoke mock' 0 'Dry-run: no changes made.' run_change 0 mock_failure
if (( EUID == 0 )); then
  check 'apply invokes mock' 0 'MOCK one two' run_change 1 mock_change one two
  check 'apply failure propagates' 1 'Administration command failed' run_change 1 mock_failure
else
  check 'CLI apply rejects non-root' 1 'Apply requires root' bash bin/usergroup.sh --apply create-group lab-new
  check 'apply rejects non-root' 1 'Apply requires root' run_change 1 mock_change
fi
printf '\nRESULT: %s passed, %s failed\n' "$passed" "$failed"
(( failed == 0 ))
