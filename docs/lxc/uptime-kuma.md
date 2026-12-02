# Uptime Kuma LXC

[Uptime Kuma](https://uptime.kuma.pet/) monitors websites, servers and services (HTTP, ping, TCP port, DNS, Docker containers...) and sends a notification when one goes down, through more than 90 services such as email, Telegram or Discord. This script installs its latest release from its [GitHub repository](https://github.com/louislam/uptime-kuma), with Node.js 26 from NodeSource.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lxc/uptime-kuma.sh)"
```

At the end, the script shows the URL of Uptime Kuma, on port `3001`. On the first visit, choose the database (SQLite, a file in the container, or an external MariaDB server), then create the admin account.

## Default settings

| Setting | Value |
|---|---|
| OS | Latest Debian |
| CPU | 1 vCPU |
| RAM | 1024 MiB |
| Disk | 4 GiB |
| Network | DHCP on `vmbr0` |
| Container | Unprivileged, starts at boot, root autologin on the console |

> [!NOTE]
> Other Debian versions and Ubuntu are available in the General settings.

## Browser Engine monitors

The **HTTP(s) - Browser Engine (Chrome/Chromium)** monitor type needs Chromium, which is not installed (about 1 GB of disk). Install it from the container's console. Uptime Kuma finds it without any setting:

```bash
apt install --no-install-recommends chromium fonts-indic fonts-noto fonts-noto-cjk
```

## Backup and restore

Uptime Kuma keeps its database, settings and screenshots in `/var/lib/uptime-kuma`, apart from the program in `/opt/uptime-kuma`. With an external MariaDB server, this folder only holds the connection settings: back up the database on that server.

Back up the container with Proxmox VE. To restore Uptime Kuma in a new container, choose this backup in the **Based on** settings and answer Yes to restoring the Uptime Kuma data: `/var/lib/uptime-kuma` is copied (from `/opt/uptime-kuma/data` in a backup made by another script) and the setup page is skipped.

## Update

Running `update` from the container's console upgrades the OS packages, Node.js included, then Uptime Kuma when a new version is out.

A new major version, such as Uptime Kuma 3, is only installed if you answer Yes when `update` offers it. Its first start migrates the database, which can take long and can't be undone: back up the container with Proxmox VE first. Answering No keeps the current major version, which usually stops getting new versions once the next one is out: `update` asks again each time.

## Credits

Originally written by [tteck](https://github.com/tteck) for [Proxmox VE Helper-Scripts](https://github.com/tteck/Proxmox).
