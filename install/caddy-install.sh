#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Author: tteck (tteckster)
# Modified by: Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://caddyserver.com/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

if is_alpine; then
  msg_info "Installing Caddy"
  install_packages caddy
  # Like Caddy's Debian package, so a log file in /var/log/caddy works
  mkdir -p /var/log/caddy
  chown caddy:caddy /var/log/caddy
  # apk neither starts a service nor enables it at boot
  enable_service caddy
  msg_ok "Installed Caddy"
else
  msg_info "Installing Caddy"
  apt_repository $var_apt_repository
  $STD apt-get update
  install_packages caddy
  msg_ok "Installed Caddy"
fi

finish_container
