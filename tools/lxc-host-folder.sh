#!/usr/bin/env bash
# Copyright (c) 2026 Salvialf
# Author: Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE

# Given by create.func when the tool runs during a container creation
if [ -z "${COMMON_FUNC:-}" ]; then
  COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
fi
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
    __  __           __     ______      __    __
   / / / /___  _____/ /_   / ____/___  / /___/ /__  __________
  / /_/ / __ \/ ___/ __/  / /_  / __ \/ / __  / _ \/ ___/ ___/
 / __  / /_/ (__  ) /_   / __/ / /_/ / / /_/ /  __/ /  (__  )
/_/ /_/\____/____/\__/  /_/    \____/_/\__,_/\___/_/  /____/
EOF
)
TOOL_NAME="Host folders"
init_tool

MOUNT_SOURCE="${MOUNT_SOURCE:-}"
MOUNT_TARGET="${MOUNT_TARGET:-}"
MOUNT_READONLY="${MOUNT_READONLY:-yes}"

# Why the container path $1 can't be used, nothing when it can
target_error() {
  local error
  error=$(mount_target_error "$1")
  if [ -n "$error" ]; then
    echo "$error"
  elif grep -qxF "$1" <<< "$(mounts | cut -f3)"; then
    echo "Container $CT_ID already has a folder mounted on $1"
  fi
}

# The container's host folders, one "mpN source target ro" line each, tab separated
mounts() {
  local line entry
  while IFS= read -r line; do
    entry=$(mount_entry "${line#*: }")
    if [ -n "$entry" ]; then
      printf '%s\t%s\n' "${line%%:*}" "$entry"
    fi
  done < <(grep -E '^mp[0-9]+: ' <<< "$(pct config "$CT_ID")" || true)
}

# Sets MOUNT_SOURCE, MOUNT_TARGET and MOUNT_READONLY, returns 1 when a question is cancelled
ask_folder() {
  local hint error
  MOUNT_SOURCE=""
  hint=$(host_mounts)
  while true; do
    MOUNT_SOURCE=$(wt --title "HOST FOLDER" --inputbox "Set the host folder to give to container $CT_ID${hint:+\nDisks and shares mounted on the host: $hint}" "$MOUNT_SOURCE") || return 1
    error=$(mount_source_error "$MOUNT_SOURCE")
    [ -n "$error" ] || break
    wt --title "HOST FOLDER" --msgbox "$error"
  done

  MOUNT_TARGET="/srv/$(basename "$MOUNT_SOURCE")"
  while true; do
    MOUNT_TARGET=$(wt --title "CONTAINER PATH" --inputbox "Set where $MOUNT_SOURCE shows in container $CT_ID" "$MOUNT_TARGET") || return 1
    error=$(target_error "$MOUNT_TARGET")
    [ -n "$error" ] || break
    wt --title "CONTAINER PATH" --msgbox "$error"
  done

  if wt --title "READ-ONLY" --yesno "Mount it read-only?\nThe container can read the files but not change them"; then
    MOUNT_READONLY="yes"
  else
    MOUNT_READONLY="no"
  fi
}

# Mounts MOUNT_SOURCE on MOUNT_TARGET, then shows who owns it in the container
add_folder() {
  local source options uid gid mode ct_uid ct_gid
  # Proxmox refuses symlinks in the path
  source=$(realpath "$MOUNT_SOURCE")
  options="$source,mp=$MOUNT_TARGET"
  if [ "$MOUNT_READONLY" == "yes" ]; then
    options+=",ro=1"
  fi
  pct set "$CT_ID" "-$(tool_free_key mp)" "$options"
  msg_ok "Gave $source to container $CT_ID as $MOUNT_TARGET"

  read -r uid gid mode <<< "$(stat -c '%u %g %a' "$source")"
  if grep -q '^lxc.idmap' <<< "$(pct config "$CT_ID")"; then
    msg_warn "Container $CT_ID has its own id mapping: check who owns $MOUNT_TARGET from inside it"
    return
  fi
  ct_uid=$(host_id_in_ct "$uid")
  ct_gid=$(host_id_in_ct "$gid")
  if [ -z "$ct_gid" ]; then
    msg_warn "In the container $MOUNT_TARGET belongs to nobody (host owner $uid:$gid is out of its range): only the permissions for others apply ($mode)"
    return
  fi
  msg_ok "In the container $MOUNT_TARGET belongs to uid ${ct_uid:-nobody} and gid $ct_gid ($mode)"
  # At creation the app's install script adds its user to the group
  if [ "${HEADER:-}" != "no" ]; then
    echo "To let an app's user read it, run in the container:"
    if grep -q '^ostype: alpine' <<< "$(pct config "$CT_ID")"; then
      echo "  addgroup -g $ct_gid <group> && addgroup <user> <group>"
    else
      echo "  groupadd -g $ct_gid <group> && usermod -aG <group> <user>"
    fi
  fi
}

# Removes the container's mount point $1 once confirmed
remove_folder() {
  local source
  source=$(mounts | awk -F '\t' -v key="$1" '$1 == key {print $2}')
  if wt --title "${TOOL_NAME^^}" --defaultno --yesno "Remove $source from container $CT_ID?\nIts files stay on the host"; then
    pct set "$CT_ID" -delete "$1"
    msg_ok "Removed $source from container $CT_ID"
  fi
}

tool_choose_ct

if [ -n "$MOUNT_SOURCE" ]; then
  MOUNT_TARGET="${MOUNT_TARGET:-/srv/$(basename "$MOUNT_SOURCE")}"
  for error in "$(mount_source_error "$MOUNT_SOURCE")" "$(target_error "$MOUNT_TARGET")"; do
    if [ -n "$error" ]; then
      msg_error "$error"
      exit 1
    fi
  done
  add_folder
else
  while true; do
    menu=("done" "Done" "add" "Add a folder")
    while IFS=$'\t' read -r key source target ro; do
      label="$source -> $target"
      if [ "$ro" == "yes" ]; then
        label+=" (read-only)"
      fi
      menu+=("$key" "$label")
    done < <(mounts)
    choice=$(wt --title "${TOOL_NAME^^}" --notags --menu "Mount host folders in container $CT_ID?\nChoose a folder to remove it" "${menu[@]}") || break
    case "$choice" in
      done) break ;;
      add) ask_folder && add_folder ;;
      *) remove_folder "$choice" ;;
    esac
  done
fi
tool_offer_restart
