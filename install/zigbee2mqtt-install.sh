#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://www.zigbee2mqtt.io/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

msg_info "Installing git"
install_packages git
msg_ok "Installed git"

install_nodejs

msg_info "Installing Zigbee2MQTT"
$STD git clone --depth 1 https://github.com/Koenkk/zigbee2mqtt.git /opt/zigbee2mqtt
cd /opt/zigbee2mqtt
corepack enable
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
$STD pnpm install --frozen-lockfile
$STD pnpm run build
msg_ok "Installed Zigbee2MQTT $(node -p "require('./package.json').version")"

msg_info "Creating the Zigbee2MQTT service"
# Not Type=notify like the official guide: Zigbee2MQTT only notifies systemd once its setup page is filled
cat <<EOF >/etc/systemd/system/zigbee2mqtt.service
[Unit]
Description=Zigbee2MQTT
Wants=network-online.target
After=network-online.target

[Service]
User=root
WorkingDirectory=/opt/zigbee2mqtt
ExecStart=/usr/bin/node index.js
Environment=NODE_ENV=production
Restart=always
RestartSec=10s

[Install]
WantedBy=multi-user.target
EOF
enable_service zigbee2mqtt
msg_ok "Created the Zigbee2MQTT service"

finish_container
