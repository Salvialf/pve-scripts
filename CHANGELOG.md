<div align="center">
  <img src="logos/pve-scripts.svg" alt="">
  <h1>Changelog</h1>
  <p>All notable changes to this project will be documented in this file.</p>
</div>

## 2026-12-08

### Added

- [Syncthing container](docs/lxc/syncthing.md) from the official Syncthing repository. It runs as the owner of its host folders, and **Based on** can restore its data from a backup.

### Changed

- The Devices category only shows the settings the app uses, or those a **Based on** backup brings.

## 2026-12-07

### Added

- [Host folders tool](docs/tools/lxc-host-folder.md) to mount host folders in a container, also in the Devices category of the settings menu.

## 2026-12-04

### Added

- [Grafana container](docs/lxc/grafana.md) from the official Grafana repository. **Based on** can restore its data from a backup.

## 2026-12-03

### Changed

- **Breaking**: Debian and Ubuntu Caddy containers now set up the Caddy repository like the other apps. In a container created before this date, `update` fails until the old repository files are removed. To fix it, run once in the container's console: `rm /etc/apt/sources.list.d/caddy-stable.list /usr/share/keyrings/caddy-stable-archive-keyring.gpg`

### Fixed

- `update` stops before changing anything when the container doesn't hold the app, now for every app (Jeedom, Mosquitto and Vaultwarden had no such check).

## 2026-12-02

### Added

- [Uptime Kuma container](docs/lxc/uptime-kuma.md) with its latest release from GitHub. `update` asks before moving to a new major version, whose database migration can't be undone. **Based on** can restore its data from a backup.

## 2026-12-01

### Fixed

- Zigbee2MQTT's `update` downloads the NodeSource repository key again each time. A renewed key no longer stops Node.js updates.

## 2026-11-30

### Added

- [InfluxDB container](docs/lxc/influxdb.md) with a choice of InfluxDB 1, 2 or 3 from the official InfluxData repository. **Based on** can restore its data from a backup.

## 2026-11-29

### Added

- [Zigbee2MQTT container](docs/lxc/zigbee2mqtt.md), installed and updated following its official Linux guide. Its setup page chooses the Zigbee adapter and the MQTT broker at first start. **Based on** can restore its data from a backup.

### Changed

- New Z-Wave JS UI containers get 1 vCPU instead of 2. Existing containers keep theirs.

## 2026-11-28

### Added

- Containers get a tag for the kind of app they run, such as `dns` for AdGuard Home or `smarthome` for Jeedom. Tags can be changed in the General settings.

### Changed

- The tag of every new container is now `pve-scripts-salvialf` instead of `salvialf-pve-scripts`. Existing containers keep the old one.

## 2026-11-25

### Added

- **Based on** can restore the Mosquitto data from the backup with all its MQTT users. The MQTT user setting takes the backup's first user and keeps its password.

### Fixed

- **Based on** no longer keeps the app settings read from the backup's data, such as the Mosquitto user or the Vaultwarden admin token, after answering No to restoring this data or choosing another backup.

## 2026-11-24

### Added

- **Based on** can restore the Vaultwarden data from the backup. Its HTTPS and admin token settings take the backup's values.

### Fixed

- **Based on** no longer leaves out some app data files in an Alpine container, such as the AdGuard Home statistics.

## 2026-11-23

### Added

- **Based on** can restore the data of AdGuard Home, Caddy and Z-Wave JS UI from the backup.
- **Based on** also takes the backup's devices (GPU, TUN, USB serial) that are plugged into this host.
- `RESET_MQTT_PASSWORD=yes update` in a [Mosquitto container](docs/lxc/mosquitto.md#users) adds an MQTT user or changes its password.

### Fixed

- A Caddyfile writing its logs to `/var/log/caddy` no longer stops Caddy from starting on Alpine: the install now creates this directory like on Debian and Ubuntu.

## 2026-11-22

### Added

- The new **Based on** category of the settings menu takes the settings of a container backup found on the host's storages: container ID, hostname, network, DNS, resources and options. Destroy the old container first to keep its ID, MAC address and IP settings.

## 2026-11-21

### Added

- Caddy can now run on Alpine for a lighter container: choose it in the General settings.

### Changed

- The container notes in Proxmox only link the device tools for the distribution containers, Jeedom and Z-Wave JS UI. The Vaultwarden notes give the admin token command instead.
- The settings menu only shows the Devices category for the distribution containers, Jeedom and Z-Wave JS UI. The device tools can still give a device to any other container after its creation.

### Fixed

- `update` restarts Mosquitto on Alpine, which kept running its old version until the container restarted.

## 2026-11-19

### Added

- [Vaultwarden container](docs/lxc/vaultwarden.md) on Alpine, with HTTPS from a self-signed certificate or a separate reverse proxy, and an optional admin page token that `RESET_ADMIN_TOKEN=yes update` can change later.

## 2026-11-14

### Added

- `update` now offers to move an Alpine container to the latest Alpine release when a newer one exists.
- `update` now says when a newer Debian release or Ubuntu LTS release exists, with a link to the official upgrade guide.

## 2026-11-13

### Changed

- On Proxmox VE 9 the device tools no longer ask to restart a running container after adding a device: it is available right away. A removal still needs a restart, which they offer.

## 2026-11-12

### Added

- AdGuard Home can now run on Alpine for a lighter container: choose it in the General settings.

## 2026-11-11

### Added

- Mosquitto can now run on Alpine for a lighter container: choose it in the General settings.

### Changed

- `update` now also upgrades the packages that need a new dependency, instead of leaving them at their old version. It still never removes a package in use, only the dependencies nothing needs anymore.
- The AdGuard Home update now shows the version it ends on, like Z-Wave JS UI.
- `update` now also brings the login banner up to date.
- The scripts no longer refuse to run when the host's default shell isn't Bash: they always run in Bash anyway.

### Fixed

- The login banner shown right after a start now waits for the IP address instead of showing `none`.
- GPU tool: in an Alpine container, the GPU now gets the right group (`video`).
- `update` no longer waits on a hidden question when a package brings a new version of a config file changed in the container: the container's version is kept.
- `update` no longer leaves its downloaded packages on the disk of Debian and Ubuntu containers.
- When `update` fails on a package, the end of the package manager's output is now shown.

## 2026-11-10

### Changed

- At creation, a network without IPv6 only gets a warning, and a DNS failure stops the script right away.

### Fixed

- The install no longer leaves its downloaded packages on the disk of Debian and Ubuntu containers.
- A failed download of the app's install script no longer ends in a false success: the script now stops before creating the container.

## 2026-11-09

### Added

- [Alpine container](docs/lxc/alpine.md), a minimal base using few resources (256 MiB of RAM, 0.5 GiB of disk).

### Changed

- The scripts no longer install `sudo` in new containers: nothing used it, everything runs as root.
- In new Debian and Ubuntu containers, `pip install` outside a Python virtual environment is refused again, as on a standard Debian.

## 2026-11-08

### Added

- [Post install tool](docs/tools/pve-post-install.md) to prepare a Proxmox VE 9 host from a single checklist: no-subscription repository and no subscription popup when the host has no subscription, high availability off on a single node, update.
- [AdGuard Home container](docs/lxc/adguard-home.md), installed and updated with AdGuard's own tools.
- [Caddy container](docs/lxc/caddy.md), installed from Caddy's official repository. `update` refreshes the repository key first, so updates no longer stop when it expires.

### Changed

- The Debian and Ubuntu versions of the settings menu are no longer a fixed list: they follow Proxmox's templates, a release showing up or going away with its template.
- The login banner no longer shows the hostname, already in the prompt.

### Fixed

- **Disable IPv6** now survives a reboot on Debian 13. To fix an existing Debian 13 container, run in its console:
  ```bash
  printf "net.ipv6.conf.all.disable_ipv6 = 1\nnet.ipv6.conf.default.disable_ipv6 = 1\n" > /etc/sysctl.d/99-disable-ipv6.conf
  sysctl -p /etc/sysctl.d/99-disable-ipv6.conf
  ```

## 2026-11-07

### Changed

- Jeedom containers no longer get **Docker support** by default: enable it in the Options category if a plugin needs Docker.

### Fixed

- The install no longer reports **IPv6 Internet Not Connected** as an error when IPv6 is disabled in the settings.

## 2026-11-06

### Added

- [Mosquitto container](docs/lxc/mosquitto.md), with its MQTT user and password set in the settings menu, so clients can connect as soon as the install ends.

## 2026-10-31

### Changed

- The **USB serial devices** setting asks first whether to give the container a device, instead of directly showing a message when none is plugged into the host.
- The login banner shows the container's OS, hostname, IP address, memory, disk and uptime, read at each login.

## 2026-10-29

### Added

- [Z-Wave JS UI container](docs/lxc/zwave-js-ui.md), with its data kept apart from the program so updates never touch it.

## 2026-10-25

### Added

- The container's Notes show the project logo, links to pve-scripts and to the app's documentation, how to update the container and where to find the device tools.

### Changed

- When an install step fails, the error shows the failed command and the end of its output, instead of the same generic message for every error.
- The storages proposed by default are the ones the Proxmox VE installer creates when they exist (`local`, `local-lvm`, `local-zfs` or `local-btrfs`), instead of the first one in alphabetical order.

### Fixed

- Jeedom: the install could sometimes fail at the `Cleaning up` step, or leave Node.js or `python3-venv` missing.
- Jeedom: Debian 13 could be chosen with the `master` or `release` branch, which don't support it yet, and the install then failed. This combination is now refused when choosing Create.

## 2026-10-24

### Changed

- The tools' windows take the logo's yellow.

## 2026-10-23

### Changed

- **Breaking**: the container scripts moved from `ct/` to `lxc/`, the docs give the new commands. The `update` command of a container created before this date still points to `ct/` and no longer works. To fix it, run once in the container's console: `sed -i 's#/ct/#/lxc/#' /usr/bin/update`

## 2026-10-19

### Added

- Tools: when the chosen container already has the device, the tool offers to remove it. It also shows the `lxc.*` lines found in the container's configuration.

## 2026-10-18

### Added

- [Ubuntu container](docs/lxc/ubuntu.md), with Ubuntu 24.04 or 26.04.

## 2026-10-11

### Added

- [GPU device tool](docs/tools/lxc-gpu.md) and [USB serial devices tool](docs/tools/lxc-usb-serial.md), also available as the **GPU device** and **USB serial devices** settings in the Devices category when creating a container.
- **Docker support** setting (Options category, unprivileged containers only): enables the `keyctl` feature Docker needs. On for Jeedom.

### Changed

- Debian container: Debian 13 by default.
- The TUN device is passed through with Proxmox's device passthrough, shown in the container's Resources, instead of an `lxc.mount.entry` line.
- `keyctl` is no longer enabled on every unprivileged container, only with the **Docker support** setting.
- The container's network interface gets the firewall flag, as in Proxmox's creation wizard. It has no effect until the firewall is enabled at both datacenter and container level.
- Hostname: spaces and underscores become hyphens, each label is limited to 63 characters.

### Removed

- The block that gave every privileged container all capabilities and access to every host device to reach the USB serial ports: use the **USB serial devices** setting at creation or the [USB serial devices tool](docs/tools/lxc-usb-serial.md) instead.
- The hardware acceleration block applied to a fixed list of apps: use the **GPU device** setting at creation or the [GPU device tool](docs/tools/lxc-gpu.md) instead.

### Fixed

- Accented letters and other non-ASCII characters were accepted in IP addresses, MAC addresses, disk sizes and hostnames under common locales, Proxmox VE's default `en_US.UTF-8` included.
- A value starting with a dash sent the settings back to an earlier window.
- `No Network!` was printed at every try while waiting for the container's IP, only a final failure is reported now.
- The `update` command left `Loading...` on screen above its confirmation.

## 2026-10-10

### Added

- [TUN device tool](docs/tools/lxc-tun.md), also available as the **TUN device** setting in the new Devices category. On for Jeedom.
- **Start at boot** setting, off by default as in Proxmox, on for Jeedom. Every container used to start at boot.
- A warning to keep the Shell open during the install.

### Changed

- A settings menu by category (General, Access, Resources, Network, DNS, Options, Devices, plus the app's own settings) replaces the start prompt and the default/advanced modes.

### Fixed

- The scripts exit with an error code when a host check fails.

## 2026-10-06

### Changed

- The **Gateway** setting is prefilled with the host's gateway.

## 2026-10-05

### Changed

- The settings windows have Next/Back navigation, and choices are menus instead of radio lists.

## 2026-09-27

### Added

- The free disk space is shown, with a warning when the container's disk doesn't fit.

### Changed

- The template and container storages are chosen in the settings, before the creation starts, instead of during it.
- Settings are validated as they are entered, and the bridge is picked from the host's list.
- The settings windows take the app's colors.

### Fixed

- An empty template list no longer bypasses the missing template check.

## 2026-09-26

### Added

- Jeedom: choice of the branch to install from a menu, or with `JEEDOM_BRANCH` on the command line.
- Jeedom: the access URL and default login are shown at the end of the install.

### Changed

- Debian container: Midnight Commander (`mc`) is no longer installed.

### Fixed

- The template matches the host's architecture.
- Error messages report the right exit code.

## 2026-09-21

### Changed

- Debian and Jeedom containers: the distribution can no longer be switched to Ubuntu.

### Fixed

- A false SSH warning in the Proxmox VE 9 web Shell.
- Template download on Proxmox VE versions whose `pveam available` output has an architecture column.

## 2026-09-19

### Added

- [Jeedom container](docs/lxc/jeedom.md).

### Changed

- Debian container: default disk size raised to 4 GiB.

## 2026-09-18

### Added

- [Debian container](docs/lxc/debian.md), from tteck's scripts, updated for Proxmox VE 8.1 to 9.x and Debian 12 or 13.
