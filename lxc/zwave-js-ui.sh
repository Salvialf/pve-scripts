#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://zwave-js.github.io/zwave-js-ui/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
 _____                                  _______    __  ______
/__  /_      ______ __   _____         / / ___/   / / / /  _/
  / /| | /| / / __ `/ | / / _ \   __  / /\__ \   / / / // /
 / /_| |/ |/ / /_/ /| |/ /  __/  / /_/ /___/ /  / /_/ // /
/____/__/|__/\__,_/ |___/\___/   \____//____/   \____/___/
EOF
)
APP="Zwave-JS-UI"
var_disk="4"
var_cpu="2"
var_ram="1024"
var_os_supported="debian ubuntu"
var_tags="smarthome"
var_onboot="yes"
var_devices="yes"
var_data="/var/lib/zwave-js-ui:/opt/zwave_store:/opt/zwave-js-ui/store"
var_color_primary="color25"
init_script

function app_update() {
  if [[ ! -d /opt/zwave-js-ui ]]; then
    msg_error "No ${APP} installation found"
    exit 1
  fi
  local release
  msg_info "Updating $APP"
  release=$(curl -fsSL https://api.github.com/repos/zwave-js/zwave-js-ui/releases/latest | grep -o '"tag_name": *"[^"]*"' | cut -d'"' -f4)
  if [ "$release" == "$(cat /opt/zwave-js-ui/version 2>/dev/null)" ]; then
    msg_ok "$APP is already up to date ($release)"
    return
  fi
  curl -fsSL -o /tmp/zwave-js-ui.zip "https://github.com/zwave-js/zwave-js-ui/releases/download/${release}/zwave-js-ui-${release}-linux.zip"
  systemctl stop zwave-js-ui
  rm -rf /opt/zwave-js-ui
  unzip -q /tmp/zwave-js-ui.zip -d /opt/zwave-js-ui
  rm /tmp/zwave-js-ui.zip
  echo "$release" >/opt/zwave-js-ui/version
  systemctl start zwave-js-ui
  msg_ok "Updated $APP to $release"
}

create_or_update
echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):8091${CL}\n"
