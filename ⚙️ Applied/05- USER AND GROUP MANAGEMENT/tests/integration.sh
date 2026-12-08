#!/usr/bin/env bash
# Real mutations. Run only in a disposable VM/container with no host account mounts.
set -euo pipefail
if [[ $# != 1 || "$1" != --disposable ]]; then
  echo 'Refusing: run only in an isolated disposable environment with --disposable.' >&2
  exit 1
fi
if (( EUID != 0 )); then
  echo 'Root required inside the disposable environment.' >&2
  exit 1
fi
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
suffix="$$-$RANDOM-$RANDOM"
user="lab-u-$suffix"
base="lab-b-$suffix"
team="lab-t-$suffix"
step=0
pass() { step=$((step+1)); printf 'PASS %02d %s\n' "$step" "$1"; }
fail() { echo "FAIL: $*" >&2; exit 1; }
absent_key() {
  local rc=0
  getent "$1" "$2" >/dev/null || rc=$?
  [[ "$rc" == 2 ]]
}
trap 'echo "Integration interrupted or failed; discard the disposable environment. No automatic cleanup on error." >&2' ERR
for name in "$user" "$base" "$team"; do
  if ! absent_key passwd "$name" || ! absent_key group "$name"; then
    fail 'Test name collision or lookup error.'
  fi
done
pass 'unique names absent'
cli() { bash bin/usergroup.sh "$@"; }
cli create-group "$base" >/dev/null
absent_key group "$base" || fail 'Dry-run created a group.'
pass 'dry-run leaves group absent'
cli --apply create-group "$base" >/dev/null
cli --apply create-group "$team" >/dev/null
pass 'created primary and supplementary groups'
cli create-user "$user" "$base" >/dev/null
absent_key passwd "$user" || fail 'Dry-run created a user.'
pass 'dry-run leaves user absent'
cli --apply create-user "$user" "$base" >/dev/null
pass 'created user'
uid=$(id -u "$user")
gid=$(id -g "$user")
base_gid=$(getent group "$base" | cut -d: -f3)
uid_min=$(awk '$1=="UID_MIN" {print $2}' /etc/login.defs)
gid_min=$(awk '$1=="GID_MIN" {print $2}' /etc/login.defs)
[[ "$uid" -ge "$uid_min" && "$gid" -ge "$gid_min" && "$gid" == "$base_gid" ]] || fail 'Incorrect UID/GID.'
pass 'UID/GID meet policy and primary group matches'
# Check only this synthetic account; never print a shadow record or password hash.
awk -F: -v u="$user" '$1==u && $2 ~ /^!/ {ok=1} END {exit !ok}' /etc/shadow || fail 'Password not locked.'
pass 'password locked'
shell=$(getent passwd "$user" | cut -d: -f7)
[[ "$shell" == /usr/sbin/nologin || "$shell" == /sbin/nologin ]] || fail 'Unexpected shell.'
pass 'noninteractive shell'
home=$(getent passwd "$user" | cut -d: -f6)
[[ ! -e "$home" ]] || fail 'Unexpected home directory.'
pass 'home directory not created'
[[ "$(id -G "$user")" == "$gid" ]] || fail 'Unexpected supplementary groups at creation.'
pass 'no initial supplementary group'
if cli remove-member "$user" "$team" >/dev/null 2>&1; then fail 'Allowed removal of nonmember.'; fi
if cli remove-member "$user" "$base" >/dev/null 2>&1; then fail 'Allowed primary-group removal.'; fi
pass 'nonmember and primary-group removal refused'
cli --apply add-member "$user" "$team" >/dev/null
pass 'added supplementary member'
team_gid=$(getent group "$team" | cut -d: -f3)
[[ " $(id -G "$user") " == *" $team_gid "* ]] || fail 'Membership missing.'
pass 'supplementary membership verified'
if cli delete-user "$user" >/dev/null 2>&1; then fail 'Allowed deletion with membership.'; fi
if cli delete-group "$base" >/dev/null 2>&1; then fail 'Allowed deletion of primary group.'; fi
if cli delete-group "$team" >/dev/null 2>&1; then fail 'Allowed deletion of populated group.'; fi
pass 'unsafe deletion plans refused'
if cli add-member "$user" "$team" >/dev/null 2>&1; then fail 'Allowed duplicate add.'; fi
pass 'duplicate addition refused'
cli --apply remove-member "$user" "$team" >/dev/null
pass 'removed supplementary member'
[[ " $(id -G "$user") " != *" $team_gid "* ]] || fail 'Membership remains.'
pass 'membership removal verified'
cli --apply delete-user "$user" >/dev/null
pass 'deleted user'
cli --apply delete-group "$team" >/dev/null
cli --apply delete-group "$base" >/dev/null
pass 'deleted groups'
for name in "$user" "$base" "$team"; do
  if ! absent_key passwd "$name" || ! absent_key group "$name"; then
    fail 'Identity remains.'
  fi
  rc=0
  grep -q "^$name:" /etc/passwd /etc/group /etc/shadow /etc/gshadow || rc=$?
  [[ "$rc" == 1 ]] || fail 'Local identity remains or file verification failed.' 
done
pass 'all test identities absent in NSS and local files'
printf 'INTEGRATION RESULT: %s checks passed\n' "$step"
