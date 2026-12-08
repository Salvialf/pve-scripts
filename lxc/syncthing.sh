#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://syncthing.net/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
   _____                  __  __    _
  / ___/__  ______  _____/ /_/ /_  (_)___  ____ _
  \__ \/ / / / __ \/ ___/ __/ __ \/ / __ \/ __ `/
 ___/ / /_/ / / / / /__/ /_/ / / / / / / / /_/ /
/____/\__, /_/ /_/\___/\__/_/ /_/_/_/ /_/\__, /
     /____/                             /____/
EOF
)
APP="Syncthing"
var_disk_debian="4"
var_disk_alpine="1"
var_os_supported="debian ubuntu alpine"
var_tags="sync"
var_onboot="yes"
var_tools="host-folder"
var_install_path="/usr/bin/syncthing"
var_data="/var/lib/syncthing/.local/state/syncthing:/root/.local/state/syncthing:/root/.config/syncthing"
var_apt_repository="syncthing https://syncthing.net/release-key.gpg https://apt.syncthing.net/ syncthing stable-v2"
var_color_primary="color32"
app_settings=(step_syncthing_gui_user step_syncthing_gui_password)
init_script

function step_syncthing_gui_user() {
  local user="$SYNCTHING_GUI_USER"
  while true; do
    user=$(wt --title "WEB INTERFACE USER" --inputbox "Set the user of the web interface" "$user") || return
    [ -n "$user" ] && break
    wt --title "WEB INTERFACE USER" --msgbox "User cannot be empty. Please try again."
  done
  SYNCTHING_GUI_USER="$user"
}

function syncthing_password_check() {
  if [ -z "$1" ]; then
    wt --title "WEB INTERFACE PASSWORD" --msgbox "Password cannot be empty. Please try again."
    return 1
  fi
}

function step_syncthing_gui_password() {
  local pw
  pw=$(ask_password "WEB INTERFACE PASSWORD" "Set the password of the web interface" "$SYNCTHING_GUI_PASSWORD" syncthing_password_check) || return
  SYNCTHING_GUI_PASSWORD="$pw"
}

function app_default_settings() {
  export SYNCTHING_GUI_USER="" SYNCTHING_GUI_PASSWORD=""
}

function app_summary() {
  local user="${SYNCTHING_GUI_USER:-not set}"
  # Back from the password step keeps the user alone
  if [ -n "$SYNCTHING_GUI_USER" ] && [ -z "$SYNCTHING_GUI_PASSWORD" ]; then
    user+=", password not set"
  fi
  echo "Web interface user: $user"
}

function app_check() {
  if [ -z "$SYNCTHING_GUI_USER" ] || [ -z "$SYNCTHING_GUI_PASSWORD" ]; then
    wt --title "WEB INTERFACE USER" --msgbox "Set the web interface user and password first\nIn the ${APP} category of the settings"
    return 1
  fi
  # Stopped and started by the data restore: Debian runs one Syncthing service per user
  if [ "$var_os" == "alpine" ]; then
    var_service="syncthing"
  else
    var_service="syncthing@syncthing"
  fi
}

# The backup's web interface user and its password hash, which Syncthing keeps as is
function app_backup_settings() {
  local source config
  read -r source _ <<< "${BACKUP_DATA[$BASE_BACKUP]}"
  config=$(read_backup_file "$source/config.xml")
  SYNCTHING_GUI_USER=$(sed -n 's|.*<user>\(.*\)</user>.*|\1|p' <<< "$config")
  SYNCTHING_GUI_PASSWORD=$(sed -n 's|.*<password>\(.*\)</password>.*|\1|p' <<< "$config")
}

# Sets the menu's user and password on the restored configuration, its keys stay
function app_post_restore() {
  local home=/var/lib/syncthing/.local/state/syncthing
  printf '%s\n' "$SYNCTHING_GUI_PASSWORD" | pct exec "$CT_ID" -- syncthing generate --home="$home" --gui-user="$SYNCTHING_GUI_USER" --gui-password=- >/dev/null
  ct_exec chown -R syncthing:syncthing /var/lib/syncthing
}

# Alpine doesn't restart a service when its package is upgraded
function app_update() {
  if is_alpine; then
    msg_info "Restarting ${APP}"
    $STD rc-service syncthing restart
    msg_ok "Restarted ${APP}"
  fi
}

create_or_update
echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):8384${CL}
         User: ${BL}${SYNCTHING_GUI_USER}${CL}\n"
