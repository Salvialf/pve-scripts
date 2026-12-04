#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://grafana.com/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

msg_info "Installing Grafana"
apt_repository $var_apt_repository
$STD apt-get update
install_packages grafana
# A restored backup's plugins take the owner of this folder
install -d -o grafana -g grafana /var/lib/grafana/plugins
enable_service grafana-server
msg_ok "Installed Grafana $(dpkg-query -W -f='${Version}' grafana)"

finish_container
