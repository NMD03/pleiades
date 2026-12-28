---
icon: lucide/download
---

# Installation

Pleiades is installed from an **installer ISO** (Anaconda). The ISO contains
the image; after installation the system follows the image on
`ghcr.io/nmd03/pleiades` and gets its updates from there, with signature
verification switched on from the start.

## Get the ISO

=== "Build it locally"

    Needs `podman`, `just` and `sudo` (the image builder runs as root):

    ```bash
    git clone https://github.com/NMD03/pleiades && cd pleiades
    just rebuild-iso localhost/pleiades latest   # build the image, then the ISO
    ```

    The ISO ends up in `output/bootiso/install.iso` (about 5 GB).

    `just build-iso` packages an image you already built, `just rebuild-iso`
    builds the image from the `Containerfile` first. See
    [Building the image](../development/building.md).

=== "From CI"

    In GitHub, run **Actions → Build disk images → Run workflow** (platform
    `amd64`). The ISO is attached to the run as an artifact. It is built from
    `ghcr.io/nmd03/pleiades:latest`.

!!! info "Which image will the system follow?"

    The installer's kickstart switches the installed system to the registry
    image with signature verification:

    ```bash
    bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:latest
    ```

    An ISO built locally with the tag `dev` follows `:dev` instead. Switching
    later is always possible, see [Updates and rollback](../system/updates.md).

## Install in a VM (Proxmox)

Copy the ISO to the host, e.g. `scp output/bootiso/install.iso
root@<host>:/var/lib/vz/template/iso/pleiades.iso`, and create a VM with:

| Setting | Value | Why |
|---|---|---|
| BIOS | **OVMF (UEFI)** with an EFI disk | bootc images expect UEFI |
| Machine | q35 | |
| CPU type | **host** | the default `kvm64` lacks instructions modern Fedora needs; also enables VMs inside Pleiades |
| Memory | 4 GB or more | installer and desktop |
| Disk | VirtIO SCSI, 40 GB or more | |
| Display | **VirGL GPU** (`virtio-gl`) | 3D acceleration; plain VirtIO-GPU renders terminals with glitches |

!!! warning "VirGL needs two libraries on the Proxmox host"

    `apt install libgl1 libegl1` on the host, then fully stop and start the VM.

Enable **Options → QEMU Guest Agent** to see the VM's IP address in the
Proxmox summary (the agent is already in the image).

## Install on real hardware

- Boot the ISO from a USB stick in **UEFI** mode.
- In the installer, tick **Encrypt my data**. Disk encryption can't easily be
  added later; on a laptop you want it.
- **Graphics:** Intel and AMD work out of the box. **NVIDIA is not
  supported** by this image (it would need Universal Blue's NVIDIA base image).

## After the installation

1. Log in with the user you created in the installer.
2. Give the machine a name (otherwise it uses whatever the network assigns):

    ```bash
    sudo hostnamectl hostname pleiades
    ```

3. Continue with [First boot](first-boot.md).
