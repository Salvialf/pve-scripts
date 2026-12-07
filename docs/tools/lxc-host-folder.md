# Host folders

Mounts folders of the Proxmox VE host in an existing container, for example a media library for Jellyfin or a disk or network share mounted on the host. The files stay on the host: the container uses them directly, without a copy.

> [!IMPORTANT]
> - Run the commands on this page in the Shell of the Proxmox VE host (node > Shell).
> - Run them as root: from another account, use `su -` first, the scripts refuse `sudo`.
> - Keep the Shell open until the script ends: leaving it stops the script.

## Usage

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/tools/lxc-host-folder.sh)"
```

Choose the container, then **Add a folder** and set:

- the host folder (the question lists the disks and network shares mounted on the host);
- where it shows in the container (`/srv/<folder name>` by default);
- whether the container can only read the files (the default) or change them too.

The list comes back after each change, to add or remove another folder. Choose **Done** to finish.

Proxmox VE 9 adds the folder to a running container right away. When a change waits for a restart, the script offers it at the end.

To skip the questions, give the container ID and the host folder. `MOUNT_TARGET` (the path in the container, `/srv/<folder name>` by default) and `MOUNT_READONLY` (`yes` by default) are optional:

```bash
CT_ID=105 MOUNT_SOURCE="/mnt/nas/media" MOUNT_TARGET="/srv/videos" MOUNT_READONLY="no" bash -c "$(curl -fsSL https://raw.githubusercontent.com/Salvialf/pve-scripts/main/tools/lxc-host-folder.sh)"
```

The paths can't contain a comma, and the host's system folders (`/etc`, `/usr`, `/var`...) are refused.

## What it does

It adds the folder to the container as a bind mount point:

```bash
pct set <CTID> -mpN <host folder>,mp=<container path>,ro=1
```

- The folder then shows in the container's Resources. The Proxmox VE interface can change its path in the container or remove it, but can't add one.
- A symbolic link is replaced by the folder it points to, which Proxmox VE requires.
- The creation scripts use this same tool for the folders added in the Devices category of the settings menu.

## Who owns the files in the container

In an unprivileged container, the host's user and group IDs 100000 to 165535 are the container's 0 to 65535: a file owned by 101000 on the host belongs to 1000 in the container. The script shows who owns the folder as the container sees it.

- A folder owned by an ID outside that range, such as the host's root, belongs to `nobody` in the container: only the permissions for others apply. To let the container change the files, give them to the matching host ID, for example `chown -R 101000:101000 <host folder>` for the container's 1000.
- An app running under its own user (Jellyfin...) doesn't own the files and needs to be in their group. When the folder is added at creation, the app's install does it, with a `host<gid>` group if the container has none with that ID. For a folder added later, the script prints the commands to run in the container.
- In a privileged container, the IDs are the same as on the host.
- A container with its own ID mapping (`lxc.idmap` lines) gets a warning: check who owns the folder from inside the container.

## Backups

The folder's content is not in the container's backups: back it up from the host. The mount point itself is part of the container's settings, so restoring a backup mounts the same host folders again. **Based on** keeps the backup's folders that still exist on the host.

## Removing a folder

Run the script again and choose the folder in the list: its files stay on the host. Or remove it from the container's Resources.

On a running container, the removal only applies after a restart, which the script offers.
