#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://www.zigbee2mqtt.io/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
 _____   _       __             ___   __  _______  ____________
/__  /  (_)___ _/ /_  ___  ___ |__ \ /  |/  / __ \/_  __/_  __/
  / /  / / __  / __ \/ _ \/ _ \__/ // /|_/ / / / / / /   / /
 / /__/ / /_/ / /_/ /  __/  __/ __// /  / / /_/ / / /   / /
/____/_/\__, /_.___/\___/\___/____/_/  /_/\___\_\/_/   /_/
       /____/
EOF
)
APP="Zigbee2MQTT"
var_disk="4"
# pnpm needs about 1 GB during installs and updates
var_ram="1024"
var_os_supported="debian ubuntu"
var_tags="smarthome"
var_onboot="yes"
var_devices="yes"
var_data="/opt/zigbee2mqtt/data"
# Zigbee2MQTT doesn't support Node.js 26 yet, and Node.js 25+ no longer ships corepack
var_nodejs="24"
var_color_primary="color214"
var_color_theme="dark"
init_script

# Restores the tracked example file that community-scripts containers rename, git pull fails without it
function app_post_restore() {
  ct_exec git -C /opt/zigbee2mqtt checkout -- data/configuration.example.yaml
}

# A successful build writes the built commit to dist/.hash
function zigbee2mqtt_up_to_date() {
  [ "$(cat dist/.hash 2>/dev/null)" == "$(git rev-parse --short=8 @{upstream})" ]
}

function app_update() {
  if [[ ! -d /opt/zigbee2mqtt ]]; then
    msg_error "No ${APP} installation found"
    exit 1
  fi
  msg_info "Updating $APP"
  cd /opt/zigbee2mqtt
  git fetch -q
  if zigbee2mqtt_up_to_date; then
    msg_ok "$APP is already up to date ($(node -p "require('./package.json').version"))"
    return
  fi
  # update.sh stops and starts the service with sudo, which the container doesn't have
  systemctl stop zigbee2mqtt
  export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
  $STD ./update.sh force
  systemctl start zigbee2mqtt
  # update.sh ends successfully even when a step fails
  if ! zigbee2mqtt_up_to_date; then
    msg_error "Unable to update $APP, run VERBOSE=yes update to see why"
    exit 1
  fi
  msg_ok "Updated $APP to $(node -p "require('./package.json').version")"
}

create_or_update
if [ "$BASE_APP_DATA" == "yes" ]; then
  echo -e "Access ${APP} at the following URL (use its frontend port if it isn't 8080):
         ${BL}http://$(get_ip):8080${CL}\n"
else
  echo -e "Finish the ${APP} setup at the following URL:
         ${BL}http://$(get_ip):8080${CL}\n"
fi
