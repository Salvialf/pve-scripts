#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://grafana.com/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
   ______           ____
  / ____/________ _/ __/___ _____  ____ _
 / / __/ ___/ __  / /_/ __  / __ \/ __  /
/ /_/ / /  / /_/ / __/ /_/ / / / / /_/ /
\____/_/   \__,_/_/  \__,_/_/ /_/\__,_/
EOF
)
APP="Grafana"
var_disk="4"
var_os_supported="debian ubuntu"
var_tags="monitoring"
var_onboot="yes"
var_install_path="/usr/share/grafana/bin/grafana"
var_data="/etc/grafana /var/lib/grafana/grafana.db /var/lib/grafana/plugins"
var_service="grafana-server"
var_apt_repository="grafana https://apt.grafana.com/gpg.key https://apt.grafana.com stable main"
var_color_primary="color202"
var_color_theme="dark"
init_script

create_or_update
if [ "$BASE_APP_DATA" == "yes" ]; then
  echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):3000${CL}\n"
else
  echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):3000${CL}
         Default login: ${BL}admin${CL}/${BL}admin${CL}, ${APP} then asks for a new password\n"
fi
