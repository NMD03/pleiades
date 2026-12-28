---
icon: lucide/container
---

# Containers and VMs

## Podman

[Podman](https://podman.io) runs containers **rootless**, as your user. A
graphical overview is available with Podman Desktop
(`io.podman_desktop.PodmanDesktop` on Flathub).

### Compose projects

`podman compose` runs `docker-compose` against Podman's Docker-compatible API.
Enable the API once (`pleiades-setup podman` does this):

```bash
systemctl --user enable --now podman.socket
```

```bash
podman compose -f compose.yaml -f compose.dev.yaml up --build --watch
podman compose down
```

!!! warning "SELinux: mounts from your home folder need `:z`"

    Fedora's SELinux keeps containers from reading files in your home folder.
    A bind mount like `./config:/app/config:ro` then fails with
    `Permission denied` inside the container. Add `z` (shared label) or `Z`
    (private to one container):

    ```yaml
    volumes:
      - ./config:/app/config:ro,z
    ```

    Docker on systems without SELinux ignores the option, so it is safe to
    commit. Named volumes don't need it.

??? info "Other things that differ from Docker"

    - Containers started by compose are named `<project>-<service>-<n>`, e.g.
      `podman exec vulniverse-backend-1 …`, not `backend`.
    - `podman compose exec` can fail with
      `write to /proc/self/oom_score_adj: Permission denied` (rootless limit);
      use `podman exec <container> …` instead.
    - Commands that ask for input need `-it`:
      `podman exec -it <container> <command>`.
    - Rootless containers can't use ports below 1024.

### Services that start with your login (Quadlets)

A Quadlet file describes a container for systemd, which then starts, restarts
and logs it like any service. Put it in `~/.config/containers/systemd/`:

```ini title="~/.config/containers/systemd/postgres.container"
[Unit]
Description=PostgreSQL for development

[Container]
Image=docker.io/library/postgres:16
PublishPort=127.0.0.1:5432:5432
Environment=POSTGRES_PASSWORD=postgres
Volume=postgres-data:/var/lib/postgresql/data

[Install]
WantedBy=default.target
```

```bash
systemctl --user daemon-reload       # generates postgres.service
systemctl --user start postgres
journalctl --user -u postgres -f
```

The [Backrest backup UI](../system/backups.md) is set up this way.

## Virtual machines

=== "Incus"

    [Incus](https://linuxcontainers.org/incus/) runs system containers and
    VMs with the same commands (`pleiades-setup incus` sets it up):

    ```bash
    incus launch images:fedora/43 dev-vm --vm
    incus exec dev-vm -- bash            # shell inside the VM
    incus console dev-vm --type=vga      # graphical console
    incus list
    ```

=== "QEMU"

    ```bash
    qemu-img create -f qcow2 test.qcow2 40G
    qemu-system-x86_64 -enable-kvm -cpu host -m 4G -smp 4 \
      -bios /usr/share/edk2/ovmf/OVMF_CODE.fd \
      -drive file=test.qcow2,if=virtio -cdrom some.iso -boot d \
      -display gtk,gl=on -device virtio-vga-gl
    ```

    `/dev/kvm` is usable by every user; no group membership is needed.

!!! note "Pleiades itself in a VM"

    VMs inside a VM need **nested virtualization**: CPU type `host` and
    nested virtualization enabled on the outer host. Check with
    `ls -l /dev/kvm`: without it, VMs don't start or are very slow.
