# Zigbee2MQTT LXC

[Zigbee2MQTT](https://www.zigbee2mqtt.io/) controls a Zigbee network through a Zigbee adapter and exposes its devices over MQTT to home automation software (Home Assistant, Jeedom, any MQTT software). It needs an MQTT broker, such as the [Mosquitto LXC](mosquitto.md). This script installs it following its [official Linux guide](https://www.zigbee2mqtt.io/guide/installation/01_linux.html), with Node.js 24 from NodeSource.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lxc/zigbee2mqtt.sh)"
```

At the end, the script shows the URL of the Zigbee2MQTT setup page, on port `8080`. Choose the Zigbee adapter and the MQTT broker there. This page can also enable the Zigbee2MQTT web interface, which then uses the same port.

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

## Zigbee adapter

The Zigbee USB adapter plugged into the host can be given to the container in the Devices category of the settings menu. For an existing container, run the [USB serial devices tool](../tools/lxc-usb-serial.md) on the host.

On the setup page, choose the adapter's `/dev/serial/by-id/...` path.

> [!WARNING]
> A device given to the container must stay plugged in: if it is missing, the container no longer starts. See [If the container no longer starts](../tools/lxc-usb-serial.md#if-the-container-no-longer-starts).

A network Zigbee adapter needs no device: set its address as `tcp://<ip>:<port>` on the setup page. See [Adapter settings](https://www.zigbee2mqtt.io/guide/configuration/adapter-settings.html).

## Backup and restore

Zigbee2MQTT keeps its settings, network data and logs in `/opt/zigbee2mqtt/data`.

Back up the container with Proxmox VE. To restore Zigbee2MQTT in a new container, choose this backup in the **Based on** settings and answer Yes to restoring the Zigbee2MQTT data: `/opt/zigbee2mqtt/data` is copied and the setup page is skipped.

## Update

Running `update` from the container's console upgrades the OS packages, then Zigbee2MQTT when a new version is out, with its official `update.sh` script.

## Credits

Originally written by [tteck](https://github.com/tteck) for [Proxmox VE Helper-Scripts](https://github.com/tteck/Proxmox).
