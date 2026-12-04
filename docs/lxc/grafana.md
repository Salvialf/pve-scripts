# Grafana LXC

[Grafana](https://grafana.com/) builds dashboards and alerts from data stored elsewhere, such as an [InfluxDB](influxdb.md), Prometheus or MySQL database. This script installs it from the official Grafana repository.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lxc/grafana.sh)"
```

At the end, the script shows the URL of Grafana, on port `3000`. The default login is `admin`/`admin`: Grafana asks for a new password at the first sign in.

## Default settings

| Setting | Value |
|---|---|
| OS | Latest Debian |
| CPU | 1 vCPU |
| RAM | 512 MiB |
| Disk | 4 GiB |
| Network | DHCP on `vmbr0` |
| Container | Unprivileged, starts at boot, root autologin on the console |

> [!NOTE]
> Other Debian versions and Ubuntu are available in the General settings.

## Backup and restore

Grafana keeps its dashboards, data sources, users and the settings made in its interface in `/var/lib/grafana/grafana.db`, the plugins you install in `/var/lib/grafana/plugins` and its configuration in `/etc/grafana`.

Back up the container with Proxmox VE. To restore Grafana in a new container, choose this backup in the **Based on** settings and answer Yes to restoring the Grafana data: these three paths are copied and the backup's users sign in as before. A backup from an older Grafana is upgraded at its first start.

## Update

Running `update` from the container's console upgrades the OS packages, Grafana included, which restarts after an upgrade. It also fetches the Grafana repository key again, which Grafana renews from time to time.

## Credits

Originally written by [tteck](https://github.com/tteck) for [Proxmox VE Helper-Scripts](https://github.com/tteck/Proxmox).
