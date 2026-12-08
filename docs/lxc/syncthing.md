# Syncthing LXC

[Syncthing](https://syncthing.net/) keeps folders in sync between devices (computers, phones, game consoles, other servers) directly over the network, without a cloud service. This script installs Syncthing from its official repository, or from the Alpine packages on Alpine.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/lxc/syncthing.sh)"
```

Set the web interface user and password in the Syncthing category of the settings menu: the container can't be created without them. At the end, the script shows the web interface address, on port `8384`.

## Default settings

| Setting | Value |
|---|---|
| OS | Latest Debian |
| CPU | 1 vCPU |
| RAM | 512 MiB (256 MiB on Alpine) |
| Disk | 4 GiB (1 GiB on Alpine) |
| Network | DHCP on `vmbr0` |
| Container | Unprivileged, starts at boot, root autologin on the console |
| Web interface user and password | Required (no default) |

> [!NOTE]
> Other Debian versions, Ubuntu and Alpine are available in the General settings.

## Folders on the host

To sync folders stored on the host, such as a disk that another container also shares, add them as **Host folders** in the Devices category of the settings menu. The files stay on the host and Syncthing uses them directly.

Syncthing runs as the `syncthing` user, which gets the ID of the first host folder's owner: the files Syncthing writes belong to that owner, like the existing ones. For example, a folder owned by the user 1000 of another container stays fully usable from that container. Syncthing can only change the files of folders owned by that same ID.

A folder can also be added later with the [Host folders tool](../tools/lxc-host-folder.md). The `syncthing` user keeps the ID it got at creation.

## Configuration

Open the web interface at `http://<container IP>:8384` and log in with the user set in the menu. To change the password later, go to Actions > Settings > GUI.

Syncthing keeps its identity (the device ID), its settings and its index in `/var/lib/syncthing/.local/state/syncthing`.

## Backup and restore

Back up the container with Proxmox VE. To restore Syncthing in a new container, for example on another distribution, choose this backup in the **Based on** settings and answer Yes to restoring the Syncthing data. The new container keeps the same device ID, so the other devices reconnect without being added again.

The synced files of host folders are not in the backup: back them up from the host. **Based on** mounts the backup's host folders again when they still exist, at the same paths, so Syncthing finds them.

## Update

Running `update` from the container's console upgrades the OS packages, Syncthing included.

## Credits

Originally written by [tteck](https://github.com/tteck) for [Proxmox VE Helper-Scripts](https://github.com/tteck/Proxmox).
