#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://www.influxdata.com/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
    ____      ______           ____  ____
   /  _/___  / __/ /_  ___  __/ __ \/ __ )
   / // __ \/ /_/ / / / / |/_/ / / / __  |
 _/ // / / / __/ / /_/ />  </ /_/ / /_/ /
/___/_/ /_/_/ /_/\__,_/_/|_/_____/_____/
EOF
)
APP="InfluxDB"
var_disk="4"
var_ram="1024"
var_os_supported="debian ubuntu"
var_tags="database"
var_onboot="yes"
var_data="/etc/influxdb/influxdb.conf /etc/influxdb/config.toml /var/lib/influxdb /etc/influxdb3 /var/lib/influxdb3"
var_color_primary="color17"
app_settings=(step_influxdb_version)
init_script

# InfluxDB 3 crashes at start on a CPU without AVX2
function host_has_avx2() {
  grep -qw avx2 /proc/cpuinfo
}

function step_influxdb_version() {
  local text="Choose the InfluxDB version to install" menu=("1" "InfluxDB 1" "2" "InfluxDB 2") version
  if [ "$BASE_APP_DATA" == "yes" ]; then
    wt --title "INFLUXDB VERSION" --msgbox "The restored data comes from InfluxDB ${INFLUXDB_VERSION}, so this version is installed\nAnswer No to restoring the data to choose another version"
    return
  fi
  if host_has_avx2; then
    menu+=("3" "InfluxDB 3 (Core)")
  else
    text+="\nInfluxDB 3 needs a CPU with AVX2, this host has none"
  fi
  version=$(wt --title "INFLUXDB VERSION" --notags --default-item "$INFLUXDB_VERSION" --menu "$text" "${menu[@]}") || return
  export INFLUXDB_VERSION="$version"
}

function app_default_settings() {
  if host_has_avx2; then
    export INFLUXDB_VERSION="3"
  else
    export INFLUXDB_VERSION="2"
  fi
}

# Data from one version can't be read by another: InfluxDB 3 has its own folders, config.toml tells InfluxDB 2 from 1
function app_backup_settings() {
  case "${BACKUP_DATA[$BASE_BACKUP]}" in
    *influxdb3*) export INFLUXDB_VERSION="3" ;;
    *config.toml*) export INFLUXDB_VERSION="2" ;;
    *) export INFLUXDB_VERSION="1" ;;
  esac
  if [ "$INFLUXDB_VERSION" == "3" ]; then
    var_service="influxdb3-core"
  else
    var_service="influxdb"
  fi
}

function app_summary() {
  echo "InfluxDB version: $INFLUXDB_VERSION"
}

# Restored InfluxDB 3 data on a host without AVX2
function app_check() {
  if [ "$INFLUXDB_VERSION" == "3" ] && ! host_has_avx2; then
    wt --title "INFLUXDB VERSION" --msgbox "InfluxDB 3 needs a CPU with AVX2, this host has none\nAnswer No to restoring the data to choose another version"
    return 1
  fi
}

function app_pre_update() {
  if [[ ! -f /etc/apt/sources.list.d/influxdata.sources ]]; then
    msg_error "No ${APP} installation found"
    exit 1
  fi
  # InfluxData renews its repository key: a copy kept from the install would end up expired and block its updates
  curl -fsSL -o /etc/apt/keyrings/influxdata.asc https://repos.influxdata.com/influxdata-archive.key
  INFLUXD_VERSION=$(influxd version 2>/dev/null || true)
}

# Unlike InfluxDB 3's, the InfluxDB 1 and 2 packages don't restart it after an upgrade
function app_update() {
  if [ "$(influxd version 2>/dev/null || true)" != "$INFLUXD_VERSION" ]; then
    msg_info "Restarting ${APP}"
    systemctl try-restart influxdb
    msg_ok "Restarted ${APP}"
  fi
}

create_or_update
case "$INFLUXDB_VERSION" in
  1)
    echo -e "Connect to the ${APP} API at the following URL:
         ${BL}http://$(get_ip):8086${CL}\n"
    ;;
  2)
    if [ "$BASE_APP_DATA" == "yes" ]; then
      echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):8086${CL}\n"
    else
      echo -e "Finish the ${APP} setup at the following URL:
         ${BL}http://$(get_ip):8086${CL}\n"
    fi
    ;;
  3)
    echo -e "Connect to the ${APP} API at the following URL:
         ${BL}http://$(get_ip):8181${CL}"
    if [ "$BASE_APP_DATA" != "yes" ]; then
      echo -e "Create its admin token in the container's console:
         ${BL}influxdb3 create token --admin${CL}"
    fi
    echo
    ;;
esac
