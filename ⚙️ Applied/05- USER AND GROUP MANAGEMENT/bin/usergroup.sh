#!/usr/bin/env bash
# Linux User & Group Management — educational, lab-scoped administration.
set -euo pipefail

# Fixed paths for CLI execution. Fixture tests source this file and set these
# variables in their own shell; the CLI never accepts alternate account files.
account_dir=/etc
login_defs=/etc/login.defs

usage() {
  cat <<'HELP'
Usage: usergroup.sh [--apply] COMMAND [ARGUMENTS]

Read-only commands:
  list-users             List NSS-visible users (UID, name, home, shell)
  list-groups            List NSS-visible groups (GID, name, members)
  inspect USER           Show one user's account and group memberships
  audit                  Report UID 0 accounts and duplicate UID/GID values

Lab commands (dry-run unless --apply is supplied):
  create-group GROUP
  create-user USER GROUP
  add-member USER GROUP
  remove-member USER GROUP
  delete-user USER
  delete-group GROUP

Lab names: 5–31 ASCII characters, lab- prefix, letters/digits at both ends of suffix.
Apply requires root and should only be used in a disposable Linux VM.
Created accounts are locked by default, have no created home, and use nologin.
HELP
}
fail() {
  printf 'Error: %s\n' "$*" >&2
  return 1
}
require_args() {
  [[ "$1" == "$2" ]] || fail "Expected $2 argument(s); got $1."
}
lab_name() {
  local LC_ALL=C
  if [[ ! "$1" =~ ^lab-[a-z0-9]([a-z0-9-]{0,25}[a-z0-9])?$ ]]; then
    fail "Invalid lab name: $1"
    return 1
  fi
}
lookup() {
  getent "$@"
}
# Validate canonical decimal IDs without Bash arithmetic on untrusted strings.
valid_id() {
  [[ "$1" =~ ^(0|[1-9][0-9]{0,9})$ ]] && (( $1 <= 4294967294 ))
}
record_valid() {
  local db=$1 record=$2 name=$3 id primary members
  [[ "$record" != *$'\n'* && "$record" == "$name:"* ]] || return 1
  case "$db" in
    passwd)
      [[ "$record" =~ ^[^:]+:[^:]*:[^:]+:[^:]+:[^:]*:[^:]*:[^:]*$ ]] || return 1
      IFS=: read -r _ _ id primary _ _ _ <<< "$record"
      valid_id "$id" && valid_id "$primary"
      ;;
    group)
      [[ "$record" =~ ^[^:]+:[^:]*:[^:]+:[^:]*$ ]] || return 1
      IFS=: read -r _ _ id members <<< "$record"
      [[ "$members" != ,* && "$members" != *, && "$members" != *,,* ]] || return 1
      valid_id "$id"
      ;;
    *) return 1 ;;
  esac
}
# Count matching rows separately from AWK's process status.
local_record() {
  local db=$1 name=$2 result count record
  case "$db" in
    passwd|group) ;;
    *) fail 'Unsupported account database.'; return 1 ;;
  esac
  if [[ ! -r "$account_dir/$db" ]] || ! result=$(awk -F: -v n="$name" '
    $1 == n {record=$0; count++}
    END {print count+0; if (count==1) print record}
  ' "$account_dir/$db"); then
    fail "Cannot read local $db database."
    return 1
  fi
  count=${result%%$'\n'*}
  case "$count" in
    0) fail "Entry not local ($db): $name"; return 1 ;;
    1) record=${result#*$'\n'} ;;
    *) fail "Duplicate local records ($db): $name"; return 1 ;;
  esac
  if ! record_valid "$db" "$record" "$name"; then
    fail "Malformed local $db record: $name"
    return 1
  fi
  printf '%s\n' "$record"
}
minimum_id() {
  local key=$1 value
  if [[ ! -r "$login_defs" ]]; then
    fail 'Cannot read login.defs.'
    return 1
  fi
  if ! value=$(awk -v key="$key" '
    $1 == key {count++; value=$2; if (NF > 2 && $3 !~ /^#/) bad=1}
    END {if (count == 1 && !bad) print value}
  ' "$login_defs") || ! valid_id "$value" || [[ "$value" == 0 ]]; then
    fail "Invalid, duplicate or missing $key in login.defs."
    return 1
  fi
  printf '%s\n' "$value"
}
count_id() {
  awk -F: -v name="$1" -v number="$2" '
    $3 ~ /^[0-9]+$/ && ($3+0) == (number+0) {count++; if ($1 == name) matched++}
    END {print count+0, matched+0}
  '
}
# Check both local files and enumerable NSS records. Numeric comparison catches
# aliases with leading zeroes even though the target itself must be canonical.
unique_id() {
  local db=$1 name=$2 number=$3 records keyed local_entry nss_count local_count
  if ! records=$(lookup "$db"); then
    fail "Cannot enumerate $db via NSS."
    return 1
  fi
  local_entry=$(local_record "$db" "$name") || return 1
  if ! keyed=$(lookup "$db" "$number") || [[ "$keyed" != "$local_entry" ]]; then
    fail "Ambiguous or missing $db ID: $number"
    return 1
  fi
  if ! nss_count=$(count_id "$name" "$number" <<< "$records") ||
     ! local_count=$(count_id "$name" "$number" < "$account_dir/$db") ||
     [[ "$nss_count" != '1 1' || "$local_count" != '1 1' ]]; then
    fail "Ambiguous or missing $db ID: $number"
    return 1
  fi
}
# Return success only when NSS and local files both indicate absence.
absent() {
  local db=$1 name=$2 rc=0 count
  lookup "$db" "$name" >/dev/null || rc=$?
  case "$rc" in
    0) fail "$db entry already exists: $name"; return 1 ;;
    2) ;;
    *) fail "Lookup failed for $db $name (exit $rc)."; return 1 ;;
  esac
  if [[ ! -r "$account_dir/$db" ]]; then
    fail "Cannot read local $db database."
    return 1
  fi
  if ! count=$(awk -F: -v n="$name" '$1 == n {count++} END {print count+0}' "$account_dir/$db"); then
    fail "Cannot check local $db database."
    return 1
  fi
  if [[ "$count" != 0 ]]; then
    fail "Local $db entry already exists: $name"
    return 1
  fi
}
checked_record() {
  local db=$1 name=$2 label=$3 record local_entry rc=0
  record=$(lookup "$db" "$name") || rc=$?
  case "$rc" in
    0) ;;
    2) fail "$label not found: $name"; return 1 ;;
    *) fail "Lookup failed for $db $name (exit $rc)."; return 1 ;;
  esac
  local_entry=$(local_record "$db" "$name") || return 1
  if [[ "$record" != "$local_entry" ]]; then
    fail "NSS/local $db mismatch: $name"
    return 1
  fi
  printf '%s\n' "$record"
}
require_local_lab_group() {
  local record gid min
  lab_name "$1" || return 1
  record=$(checked_record group "$1" Group) || return 1
  IFS=: read -r _ _ gid _ <<< "$record"
  min=$(minimum_id GID_MIN) || return 1
  if (( gid < min || gid == 0 )); then
    fail "Protected group: $1"
    return 1
  fi
  unique_id group "$1" "$gid" || return 1
  printf '%s\n' "$gid"
}
require_local_lab_user() {
  local record uid gid shell min primary primary_gid
  lab_name "$1" || return 1
  record=$(checked_record passwd "$1" User) || return 1
  IFS=: read -r _ _ uid gid _ _ shell <<< "$record"
  min=$(minimum_id UID_MIN) || return 1
  if (( uid < min || uid == 0 )); then
    fail "Protected user: $1"
    return 1
  fi
  unique_id passwd "$1" "$uid" || return 1
  if [[ "$shell" != /usr/sbin/nologin && "$shell" != /sbin/nologin ]]; then
    fail "User must have a nologin shell: $1"
    return 1
  fi
  primary=$(lookup group "$gid") || { fail "Cannot resolve primary group: $gid"; return 1; }
  primary_gid=$(require_local_lab_group "${primary%%:*}") || return 1
  if [[ "$primary_gid" != "$gid" ]]; then
    fail "Primary group mismatch: $1"
    return 1
  fi
  printf '%s\n' "$gid"
}
# Check exact comma-delimited local membership, not effective NSS membership.
is_member() {
  local record=$1 user=$2 members
  members=${record##*:}
  [[ ",$members," == *",$user,"* ]]
}
run_change() {
  local apply="$1"; shift
  if ! command -v "$1" >/dev/null; then
    fail "Required command unavailable: $1"
    return 1
  fi
  printf 'Command:'
  printf ' %q' "$@"
  printf '\n'
  if [[ "$apply" == 0 ]]; then
    printf 'Dry-run: no changes made.\n'
    return 0
  fi
  if (( EUID != 0 )); then
    fail 'Apply requires root.'
    return 1
  fi
  if ! "$@"; then
    fail 'Administration command failed; inspect system state before retrying.'
    return 1
  fi
  printf 'Applied successfully.\n'
}
list_users() {
  local records
  records=$(lookup passwd) || return 1
  printf 'UID\tUSER\tHOME\tSHELL\n'
  awk -F: 'BEGIN{OFS="\t"}{print $3,$1,$6,$7}' <<< "$records"
}
list_groups() {
  local records
  records=$(lookup group) || return 1
  printf 'GID\tGROUP\tMEMBERS\n'
  awk -F: 'BEGIN{OFS="\t"}{print $3,$1,($4=="" ? "-" : $4)}' <<< "$records"
}
inspect_user() {
  local record
  [[ "$1" =~ ^[a-zA-Z_][a-zA-Z0-9_.-]*\$?$ ]] || { fail 'Invalid user name.'; return 1; }
  local rc=0
  record=$(lookup passwd "$1") || rc=$?
  case "$rc" in
    0) ;;
    2) fail "User not found: $1"; return 1 ;;
    *) fail "User lookup failed (exit $rc): $1"; return 1 ;;
  esac
  if ! record_valid passwd "$record" "$1"; then
    fail "Malformed or ambiguous NSS user record: $1"
    return 1
  fi
  awk -F: '{printf "User: %s\nUID: %s\nGID: %s\nHome: %s\nShell: %s\n",$1,$3,$4,$6,$7}' <<< "$record"
  id -- "$1"
}
audit_accounts() {
  local users groups
  users=$(lookup passwd) || return 1
  groups=$(lookup group) || return 1
  printf 'UID 0 accounts:\n'
  awk -F: '$3 ~ /^[0-9]+$/ && ($3+0)==0 {print "  " $1}' <<< "$users"
  printf 'Duplicate UIDs (review, not automatically vulnerabilities):\n'
  awk -F: '$3 ~ /^[0-9]+$/ {key=sprintf("%.0f",$3+0); n[key]++; names[key]=names[key] " " $1} END {for(i in n) if(n[i]>1) print "  " i ":" names[i]}' <<< "$users" | sort
  printf 'Duplicate GIDs (review):\n'
  awk -F: '$3 ~ /^[0-9]+$/ {key=sprintf("%.0f",$3+0); n[key]++; names[key]=names[key] " " $1} END {for(i in n) if(n[i]>1) print "  " i ":" names[i]}' <<< "$groups" | sort
  printf 'Scope: NSS-visible accounts; no shadow database queried; password fields not displayed.\n'
}
# Refuse to delete groups used as primary groups in either visible database.
check_unused_group() {
  local gid=$1 records count
  if ! records=$(lookup passwd); then
    fail 'Cannot enumerate users for group deletion.'
    return 1
  fi
  if [[ ! -r "$account_dir/passwd" ]] || ! count=$(awk -F: -v gid="$gid" '
    $4 ~ /^[0-9]+$/ && ($4+0)==(gid+0) {count++}
    END {print count+0}
  ' "$account_dir/passwd" - <<< "$records"); then
    fail 'Cannot check primary group usage.'
    return 1
  fi
  if [[ "$count" != 0 ]]; then
    fail 'Group is a primary group of an existing account.'
    return 1
  fi
}
# userdel removes local supplementary memberships as a side effect. Require
# explicit removal first, so deletion cannot silently change other groups.
check_no_memberships() {
  local user=$1 count
  if [[ ! -r "$account_dir/group" ]] || ! count=$(awk -F: -v user="$user" '
    {n=split($4,m,","); for(i=1;i<=n;i++) if(m[i]==user) count++}
    END {print count+0}
  ' "$account_dir/group"); then
    fail 'Cannot check supplementary memberships.'
    return 1
  fi
  if [[ "$count" != 0 ]]; then
    fail 'User still has local supplementary memberships; remove them before deletion.'
    return 1
  fi
}
main() {
  local apply=0 cmd user group gid primary records nologin
  if [[ "${1:-}" == --apply ]]; then
    apply=1
    shift
  fi
  cmd=${1-help}
  if (( $# > 0 )); then
    shift
  fi
  if [[ "$apply" == 1 && "$cmd" =~ ^(create-group|create-user|add-member|remove-member|delete-user|delete-group)$ ]]; then
    if (( EUID != 0 )); then
      fail 'Apply requires root.'
      return 1
    fi
  fi
  case "$cmd" in
    help|-h|--help)
      require_args "$#" 0 || return 1
      [[ "$apply" == 0 ]] || { fail '--apply is only for lab commands.'; return 1; }
      usage
      ;;
    list-users|list-groups|audit)
      require_args "$#" 0 || return 1
      [[ "$apply" == 0 ]] || { fail '--apply is only for lab commands.'; return 1; }
      case "$cmd" in
        list-users) list_users ;;
        list-groups) list_groups ;;
        audit) audit_accounts ;;
      esac
      ;;
    inspect)
      require_args "$#" 1 || return 1
      [[ "$apply" == 0 ]] || { fail '--apply is only for lab commands.'; return 1; }
      inspect_user "$1"
      ;;
    create-group)
      require_args "$#" 1 || return 1
      lab_name "$1" || return 1
      absent group "$1" || return 1
      absent passwd "$1" || return 1
      minimum_id GID_MIN >/dev/null || return 1
      run_change "$apply" groupadd "$1"
      ;;
    create-user)
      require_args "$#" 2 || return 1
      user=$1
      group=$2
      lab_name "$user" || return 1
      absent passwd "$user" || return 1
      # userdel may remove a same-named private group on some systems.
      absent group "$user" || return 1
      minimum_id UID_MIN >/dev/null || return 1
      require_local_lab_group "$group" >/dev/null || return 1
      nologin=/usr/sbin/nologin
      [[ -x "$nologin" ]] || nologin=/sbin/nologin
      [[ -x "$nologin" ]] || { fail 'nologin not found.'; return 1; }
      run_change "$apply" useradd -M -N -g "$group" -G '' -s "$nologin" -p '!' "$user"
      ;;
    add-member|remove-member)
      require_args "$#" 2 || return 1
      user=$1
      group=$2
      lab_name "$user" || return 1
      lab_name "$group" || return 1
      primary=$(require_local_lab_user "$user") || return 1
      gid=$(require_local_lab_group "$group") || return 1
      [[ "$primary" != "$gid" ]] || { fail 'Target is the primary group; only supplementary membership is managed.'; return 1; }
      records=$(checked_record group "$group" Group) || return 1
      if [[ "$cmd" == add-member ]]; then
        if is_member "$records" "$user"; then
          fail "User is already a supplementary member: $user"
          return 1
        fi
        run_change "$apply" gpasswd -a "$user" "$group"
      else
        if ! is_member "$records" "$user"; then
          fail "User is not a removable supplementary member: $user"
          return 1
        fi
        run_change "$apply" gpasswd -d "$user" "$group"
      fi
      ;;
    delete-user)
      require_args "$#" 1 || return 1
      require_local_lab_user "$1" >/dev/null || return 1
      absent group "$1" || return 1
      check_no_memberships "$1" || return 1
      run_change "$apply" userdel "$1"
      ;;
    delete-group)
      require_args "$#" 1 || return 1
      group=$1
      gid=$(require_local_lab_group "$group") || return 1
      check_unused_group "$gid" || return 1
      records=$(checked_record group "$group" Group) || return 1
      [[ -z "${records##*:}" ]] || { fail 'Group still has supplementary members.'; return 1; }
      run_change "$apply" groupdel "$group"
      ;;
    *) fail "Unknown command: $cmd"; return 1;;
  esac
}
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  # Fixed executable search path for privileged invocations.
  export PATH=/usr/sbin:/usr/bin:/sbin:/bin
  export LC_ALL=C
  if [[ "$OSTYPE" != linux* ]]; then
    fail 'Unsupported environment: Linux required.'
    exit 1
  fi
  for tool in getent awk id sort; do
    if ! command -v "$tool" >/dev/null; then
      fail "Required command unavailable: $tool"
      exit 1
    fi
  done
  main "$@"
fi
