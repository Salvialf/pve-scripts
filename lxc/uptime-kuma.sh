#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://uptime.kuma.pet/

COMMON_FUNC=$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lib/common.func) || { echo "Unable to download common.func"; exit 1; }
source /dev/stdin <<< "$COMMON_FUNC"

LOGO=$(cat <<"EOF"
   __  __      __  _                   __ __
  / / / /___  / /_(_)___ ___  ___     / //_/_  ______ ___  ____ _
 / / / / __ \/ __/ / __ `__ \/ _ \   / ,< / / / / __ `__ \/ __ `/
/ /_/ / /_/ / /_/ / / / / / /  __/  / /| / /_/ / / / / / / /_/ /
\____/ .___/\__/_/_/ /_/ /_/\___/  /_/ |_\__,_/_/ /_/ /_/\__,_/
    /_/
EOF
)
APP="Uptime Kuma"
var_disk="4"
# npm needs about 500 MB during installs and updates
var_ram="1024"
var_os_supported="debian ubuntu"
var_tags="monitoring"
var_onboot="yes"
var_data="/var/lib/uptime-kuma:/opt/uptime-kuma/data"
var_nodejs="26"
var_color_primary="color78"
var_color_theme="dark"
init_script

# Latest stable release of major version $1
function uptime_kuma_release() {
  curl -fsSL "https://api.github.com/repos/louislam/uptime-kuma/releases?per_page=100" |
    node -e 'const releases = JSON.parse(require("fs").readFileSync(0)); console.log(releases.find((release) => !release.prerelease && release.tag_name.startsWith(process.argv[1] + ".")).tag_name)' "$1"
}

function app_update() {
  if [[ ! -d /opt/uptime-kuma ]]; then
    msg_error "No ${APP} installation found"
    exit 1
  fi
  local installed release
  cd /opt/uptime-kuma
  installed=$(node -p "require('./package.json').version")
  release=$(curl -fsSL https://api.github.com/repos/louislam/uptime-kuma/releases/latest | grep -o '"tag_name": *"[^"]*"' | cut -d'"' -f4)
  if [ "${release%%.*}" -gt "${installed%%.*}" ] && ! wt --defaultno --title "UPTIME KUMA ${release%%.*}" --yesno "Uptime Kuma $release is available, this container runs $installed.\nIts first start migrates the database, which can take long and can't be undone: back up the container from Proxmox first.\nUpgrade now?"; then
    release=$(uptime_kuma_release "${installed%%.*}")
  fi
  if [ "$release" == "$installed" ]; then
    msg_ok "$APP is already up to date ($installed)"
    return
  fi
  msg_info "Updating $APP to $release"
  # Before stopping anything: a release without its web interface leaves the installed version running
  curl -fsSL -o /tmp/uptime-kuma-dist.tar.gz "https://github.com/louislam/uptime-kuma/releases/download/${release}/dist.tar.gz"
  systemctl stop uptime-kuma
  $STD git fetch --depth 1 origin tag "$release"
  $STD git checkout --force "$release"
  $STD npm install --omit dev --no-audit
  rm -rf dist
  tar -xzf /tmp/uptime-kuma-dist.tar.gz
  rm /tmp/uptime-kuma-dist.tar.gz
  systemctl start uptime-kuma
  msg_ok "Updated $APP to $release"
}

create_or_update
if [ "$BASE_APP_DATA" == "yes" ]; then
  echo -e "Access ${APP} at the following URL:
         ${BL}http://$(get_ip):3001${CL}\n"
else
  echo -e "Finish the ${APP} setup at the following URL:
         ${BL}http://$(get_ip):3001${CL}\n"
fi
