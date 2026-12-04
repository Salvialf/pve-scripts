# InfluxDB LXC

[InfluxDB](https://www.influxdata.com/) is a time series database: home automation software, monitoring agents and dashboards such as [Grafana](grafana.md) store and read measurements in it. This script installs InfluxDB 1, 2 or 3 from the official InfluxData repository.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lxc/influxdb.sh)"
```

Choose the version in the InfluxDB category of the settings menu. Each major version is a separate product with its own query languages and storage, and one can't read the data of another:

| Version | Package | Port | Web interface | Authentication |
|---|---|---|---|---|
| InfluxDB 1 | `influxdb` | `8086` | None | Off by default |
| InfluxDB 2 | `influxdb2` | `8086` | Built in | Set up on first visit |
| InfluxDB 3 (Core) | `influxdb3-core` | `8181` | None | Token required |

> [!NOTE]
> InfluxDB 3 needs a CPU with AVX2 (most Intel CPUs since 2013 and AMD CPUs since 2015, but not some low power ones such as Celeron J4125 or Pentium N5000). On a host without it, the menu doesn't offer InfluxDB 3 and installs InfluxDB 2 by default.

## Default settings

| Setting | Value |
|---|---|
| OS | Latest Debian |
| CPU | 1 vCPU |
| RAM | 1024 MiB |
| Disk | 4 GiB |
| Network | DHCP on `vmbr0` |
| Container | Unprivileged, starts at boot, root autologin on the console |
| InfluxDB version | InfluxDB 3, or InfluxDB 2 on a host without AVX2 |

> [!NOTE]
> Other Debian versions and Ubuntu are available in the General settings.

The disk space needed depends on how much data is stored and for how long: set the disk size in the Resources settings accordingly.

## First steps

- **InfluxDB 1**: the API answers at once on port `8086`, without authentication. To require a user, see [Authentication and authorization](https://docs.influxdata.com/influxdb/v1/administration/authentication_and_authorization/).
- **InfluxDB 2**: open the URL the script shows at the end to create the first user, organization and bucket.
- **InfluxDB 3**: every request needs a token. Create the admin token from the container's console. It is shown only once:

  ```bash
  influxdb3 create token --admin
  ```

  To change or recover the token, see [Regenerate an admin token](https://docs.influxdata.com/influxdb3/core/admin/tokens/admin/regenerate/).

Chronograf and Telegraf are not installed. Both come from the InfluxData repository already set up in the container:

- **Chronograf** (`apt install chronograf`): web interface made for InfluxDB 1, also usable with InfluxDB 2 and 3 through InfluxQL.
- **Telegraf** (`apt install telegraf`): agent that collects metrics and writes them to InfluxDB 1, 2 or 3.

To build dashboards from this data, the [Grafana script](grafana.md) creates a separate container.

## Backup and restore

| Version | Settings | Data |
|---|---|---|
| InfluxDB 1 | `/etc/influxdb/influxdb.conf` | `/var/lib/influxdb` |
| InfluxDB 2 | `/etc/influxdb/config.toml` | `/var/lib/influxdb` |
| InfluxDB 3 | `/etc/influxdb3` | `/var/lib/influxdb3` |

Back up the container with Proxmox VE. To restore InfluxDB in a new container, choose this backup in the **Based on** settings and answer Yes to restoring the InfluxDB data: the version setting follows the backup's version and can't be changed while its data is restored.

## Update

Running `update` from the container's console upgrades the OS packages, InfluxDB included, then restarts InfluxDB if it was upgraded. It also fetches the InfluxData repository key again, which InfluxData renews from time to time.

## Moving to another major version

Each InfluxDB major version stores its data in its own format. Neither `update` nor restoring a backup moves the data to another major version: a restored backup keeps its version. To change version, follow the InfluxData documentation: [Upgrade from InfluxDB 1.x to 2](https://docs.influxdata.com/influxdb/v2/install/upgrade/v1-to-v2/) converts the data, while [Migrate from InfluxDB v1 or v2](https://docs.influxdata.com/influxdb3/core/get-started/migrate-from-influxdb-v1-v2/) to InfluxDB 3 covers moving the clients to its compatibility APIs.

## Credits

Originally written by [tteck](https://github.com/tteck) for [Proxmox VE Helper-Scripts](https://github.com/tteck/Proxmox).
