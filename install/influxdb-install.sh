#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://www.influxdata.com/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

case "$INFLUXDB_VERSION" in
  1) package="influxdb" service="influxdb" ;;
  2) package="influxdb2" service="influxdb" ;;
  3) package="influxdb3-core" service="influxdb3-core" ;;
esac

msg_info "Installing InfluxDB ${INFLUXDB_VERSION}"
curl -fsSL -o /etc/apt/keyrings/influxdata.asc https://repos.influxdata.com/influxdata-archive.key
cat <<EOF >/etc/apt/sources.list.d/influxdata.sources
Types: deb
URIs: https://repos.influxdata.com/debian
Suites: stable
Components: main
Signed-By: /etc/apt/keyrings/influxdata.asc
EOF
$STD apt-get update
install_packages "$package"
# The packages enable the service without starting it
enable_service "$service"
version=$(dpkg-query -W -f='${Version}' "$package")
msg_ok "Installed InfluxDB ${version%-*}"

finish_container
