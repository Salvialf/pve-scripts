#!/usr/bin/env bash
# Copyright (c) 2021-2024 tteck
# Copyright (c) 2026 Salvialf
# Author: tteck (tteckster) | Salvialf
# License: MIT | https://github.com/Salvialf/pve-scripts/raw/main/LICENSE
# Source: https://syncthing.net/

source /dev/stdin <<< "$COMMON_FUNC"
source /dev/stdin <<< "$INSTALL_FUNC"
prepare_container

# Before the package, which keeps an existing user. Takes the first host folder's owner, so the files Syncthing writes belong to it
msg_info "Creating the syncthing user"
uid="${MOUNT_UIDS%% *}"
if is_alpine; then
  $STD addgroup -S ${uid:+-g "$uid"} syncthing
  $STD adduser -S -D -H -h /var/lib/syncthing -s /sbin/nologin -G syncthing ${uid:+-u "$uid"} syncthing
else
  $STD groupadd --system ${uid:+--gid "$uid"} syncthing
  # Warns that a uid from 1000 isn't a system one
  $STD useradd --system ${uid:+--uid "$uid"} --gid syncthing --home-dir /var/lib/syncthing --shell /usr/sbin/nologin syncthing
fi
msg_ok "Created the syncthing user${uid:+ (uid $uid)}"

msg_info "Installing Syncthing"
if is_alpine; then
  install_packages syncthing syncthing-openrc
else
  apt_repository $var_apt_repository
  $STD apt-get update
  install_packages syncthing
fi
msg_ok "Installed Syncthing"

# SYNCTHING_GUI_USER and SYNCTHING_GUI_PASSWORD are exported by lxc/syncthing.sh
msg_info "Configuring Syncthing"
home=/var/lib/syncthing/.local/state/syncthing
printf '%s\n' "$SYNCTHING_GUI_PASSWORD" | $STD syncthing generate --home="$home" --gui-user="$SYNCTHING_GUI_USER" --gui-password=-
sed -i 's|<address>127.0.0.1:8384</address>|<address>0.0.0.0:8384</address>|' "$home/config.xml"
chown -R syncthing:syncthing /var/lib/syncthing
if is_alpine; then
  enable_service syncthing
else
  enable_service syncthing@syncthing
fi
msg_ok "Configured Syncthing"

finish_container
