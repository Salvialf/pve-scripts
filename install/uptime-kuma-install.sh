#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://uptime.kuma.pet/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

msg_info "Installing git and ping"
install_packages git iputils-ping
msg_ok "Installed git and ping"

install_nodejs

msg_info "Installing Uptime Kuma"
RELEASE=$(curl -fsSL https://api.github.com/repos/louislam/uptime-kuma/releases/latest | grep -o '"tag_name": *"[^"]*"' | cut -d'"' -f4)
$STD git clone --depth 1 --branch "$RELEASE" https://github.com/louislam/uptime-kuma.git /opt/uptime-kuma
cd /opt/uptime-kuma
$STD npm ci --omit dev --no-audit
# The web interface, what npm run download-dist does but failing when the release lacks it
curl -fsSL "https://github.com/louislam/uptime-kuma/releases/download/${RELEASE}/dist.tar.gz" | tar -xz
msg_ok "Installed Uptime Kuma $RELEASE"

msg_info "Creating the Uptime Kuma service"
useradd --system --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin uptime-kuma
cat <<EOF >/etc/systemd/system/uptime-kuma.service
[Unit]
Description=Uptime Kuma
Wants=network-online.target
After=network-online.target

[Service]
User=uptime-kuma
WorkingDirectory=/opt/uptime-kuma
ExecStart=/usr/bin/npm start
StateDirectory=uptime-kuma
Environment=DATA_DIR=/var/lib/uptime-kuma/
Restart=always

[Install]
WantedBy=multi-user.target
EOF
enable_service uptime-kuma
msg_ok "Created the Uptime Kuma service"

finish_container
