---
icon: lucide/archive
---

# Backups

Pleiades doesn't need a full system backup: the operating system is the image
(rebuilt from the repository, `bootc rollback` returns to the previous
version), and apps, dotfiles and dev boxes are recreated by `pleiades-setup`.
What a reinstall **can't** recreate is your data.

## What to back up

| Path | Contents |
|---|---|
| `~` (`/var/home/<user>`) | projects, documents, `~/.ssh`, `~/.gnupg`, keyrings (`~/.local/share/keyrings`), Flatpak app data (`~/.var/app`) |
| changes in `/etc` | usually few; list them with `sudo ostree admin config-diff` |

Skip what is rebuilt anyway: `~/.cache`, `node_modules`, `.venv`,
`~/.local/share/containers` (container images).

## Backrest

[Backrest](https://github.com/garethgeorge/backrest) is a web UI and scheduler
for [restic](https://restic.net): encrypted, deduplicated backups to a local
disk, NAS, SFTP, S3 and more. It runs as a rootless Podman container managed
by systemd (a Quadlet), so nothing is added to the image and it updates
itself.

### Install

```bash
pleiades-setup backrest
```

This installs `~/.config/containers/systemd/backrest.container` (template:
`/usr/share/pleiades/backrest.container`), starts it, enables automatic image
updates, and enables lingering, so scheduled backups also run while you're
logged out.

Open <http://localhost:9898> and set a username and password.

### Set up a backup

1. **Add a repository** (where backups go), e.g. a USB disk or a NAS.

    !!! danger "Keep the repository password safe"

        Without it, the backups can't be restored. Store it in your password
        manager, not only on the machine being backed up.

2. **Add a plan** (what and when):
    - Paths: `/userdata`, your home folder, mounted read-only
    - Excludes, for example:

        ```
        /userdata/.cache
        /userdata/.local/share/containers
        /userdata/**/node_modules
        /userdata/**/.venv
        /userdata/restore
        ```

    - Schedule and retention, e.g. daily, keep 7 daily / 4 weekly / 6 monthly

3. Run the plan once with **Backup now** and check it finishes.

### Restore

In the UI, open a snapshot, pick files and restore them to `/restore`. They
appear in `~/restore` on the host; copy them back from there.

### Back up to a local disk

The container only sees your home folder. For a USB disk, add a mount to
`~/.config/containers/systemd/backrest.container`:

```ini
Volume=/run/media/%u/backup-disk:/repos/usb:Z
```

Then `systemctl --user daemon-reload && systemctl --user restart backrest`,
and use `/repos/usb` as the repository path.

### Manage

```bash
systemctl --user status backrest      # running?
journalctl --user -u backrest -f      # logs
systemctl --user restart backrest     # after editing the .container file
```
