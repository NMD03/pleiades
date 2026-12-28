---
icon: lucide/refresh-cw
---

# Updates and rollback

Pleiades is updated as a whole: an update downloads the new image, prepares it
as a new **deployment** next to the running one, and switches to it on the
next boot. The previous deployment stays on disk, so you can always go back.

!!! info "No `dnf install` on the host"

    The system is the image. Packages are added in this repository and arrive
    with the next update. For other software use Flatpak or a
    [distrobox](../development/distrobox.md).

## Image tags

CI publishes to `ghcr.io/nmd03/pleiades`:

| Tag | Built from | Changes |
|---|---|---|
| `latest` | `main` | on every push to `main` and daily |
| `YYYYMMDD`, `latest.YYYYMMDD` | `main` | only by another build on the same day |
| `dev` | `dev` | on every push to `dev` |
| `dev.YYYYMMDD` | `dev` | only by another build on the same day |
| `1.0.0`, `1.0` | a [release](releases.md) | `1.0.0` never, `1.0` follows 1.0.x |

Use `latest` for daily use, `dev` to test changes before they are merged, and
a release or dated tag to stay on a known good version. All tags:
[GitHub packages](https://github.com/NMD03/pleiades/pkgs/container/pleiades)
or `skopeo list-tags docker://ghcr.io/nmd03/pleiades`.

## Status

```bash
sudo bootc status
```

| Entry | Meaning |
|---|---|
| **booted** | what is running now |
| **staged** | a downloaded update, active after the next boot |
| **rollback** | the previous deployment, used by `bootc rollback` |

Each entry shows the image, its version (e.g. `dev.20261205`) and digest.

## Updating

=== "Automatic"

    Updates are downloaded and prepared in the background **every day at
    04:00** (on non-metered connections only) and become active the next time
    **you** reboot. Nothing reboots on its own; `bootc status` shows a
    **staged** entry when one is waiting.

    Flatpak apps update on their own timers too.

=== "Now"

    ```bash
    sudo bootc upgrade --check    # is a newer image available?
    sudo bootc upgrade            # download and stage it
    sudo bootc upgrade --apply    # ... and reboot right away
    ```

=== "Everything at once"

    ```bash
    ujust update
    ```

    Runs `rpm-ostree update` (the system image, staged), `flatpak update` and
    `distrobox upgrade -a` (packages in **all** your boxes). No reboot.
    `ujust update prompt` asks before each step.

## Rollback

If an update breaks something, go back:

```bash
sudo bootc rollback           # previous deployment on the next boot
sudo bootc rollback --apply   # ... and reboot right away
```

The two deployments swap places, so running it again returns to the newer
one. A rollback discards a staged update. At boot you can also pick the
previous deployment in the boot menu.

!!! warning "Waiting for a fix"

    The next automatic update stages the broken image again. To stay on the
    old version until a fix is published, switch to a dated or release tag
    instead (next section).

## Switching tags

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:dev       # follow dev
sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:latest    # back to main
sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:1.0.0     # pin a release
```

`switch` downloads the image and stages it; from then on `bootc upgrade`
follows the new tag. Add `--apply` to reboot right away.

!!! danger "Always pass `--enforce-container-sigpolicy`"

    Without it, the system stops checking signatures for future updates. See
    [Signature verification](signing.md).

`1.0.0` never changes, and a dated tag doesn't change after its day, so the system gets no updates
until you switch back to `latest` or `dev`.

## Testing a local build

Boot an image built with `just build`, without pushing it:

```bash
just build localhost/pleiades dev
sudo podman image scp $USER@localhost::localhost/pleiades:dev root@localhost::
sudo bootc switch --transport containers-storage localhost/pleiades:dev
sudo reboot
```

Local images aren't signed and get no updates. Switch back to the registry
afterwards with `--enforce-container-sigpolicy`.

## What survives updates

| Path | On update / rollback |
|---|---|
| `/usr` | replaced by the new image (read-only) |
| `/etc` | merged: files you changed keep your version, the others get the new image's. A rollback also restores the older `/etc` |
| `/var`, `/var/home` (your `~`) | never touched: your files, Flatpaks, containers, Incus |

List your local `/etc` changes with `sudo ostree admin config-diff`.

## Troubleshooting

| Problem | Fix |
|---|---|
| `bootc upgrade` finds nothing, but CI built a new image | check which tag you follow (`bootc status`) and that the CI run for that branch has finished |
| Changes from the repo are missing | they're only in images built after a push to the branch you follow (`dev` or `main`) |
| A file in `/etc` keeps an old version | you changed it locally, so updates keep yours: compare with `/usr/etc/<file>` and merge or delete it |
| Update refused: `Source image rejected` | the image's signature didn't verify, see [Signature verification](signing.md) |
