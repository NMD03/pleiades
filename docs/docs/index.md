---
icon: lucide/home
---

# Pleiades

<div align="center" markdown>

![Pleiades logo](images/pleiades_logo_light.png#only-light){ width="360" }
![Pleiades logo](images/pleiades_logo_dark.png#only-dark){ width="360" }

</div>

**Pleiades is a Fedora-based immutable Linux workstation**, built as a signed
container image around the [Sway](https://swaywm.org) Wayland compositor and a
terminal-centric development setup. It updates atomically and can always roll
back to the previous version.

!!! quote "The name"

    The Pleiades, also known as the Seven Sisters or Messier 45 (M45), is a
    young open star cluster in the constellation Taurus. Its brightest members
    are hot, blue stars that form a tight grouping visible to the unaided eye.

## Get started

<div class="grid cards" markdown>

-   :lucide-download: **Install Pleiades**

    ---

    Get the installer ISO, install in a VM or on real hardware.

    [:octicons-arrow-right-24: Installation](getting-started/installation.md)

-   :lucide-wand-sparkles: **Set it up**

    ---

    One command sets up shell, apps, Incus, Podman and dev boxes.

    [:octicons-arrow-right-24: First boot](getting-started/first-boot.md)

-   :lucide-keyboard: **Use the desktop**

    ---

    Sway, the lock screen, monitors and every shortcut.

    [:octicons-arrow-right-24: Keyboard shortcuts](desktop/shortcuts.md)

-   :lucide-refresh-cw: **Keep it up to date**

    ---

    Automatic updates, rollback, image tags and signed images.

    [:octicons-arrow-right-24: Updates and rollback](system/updates.md)

</div>

## What makes it different

Pleiades is not installed and then changed package by package. The whole
operating system is a **container image** built in CI from this repository:

```mermaid
flowchart TD
    A["Fedora bootc base image<br/>(kernel, systemd, bootc)"] --> B["Pleiades image build<br/>(GitHub Actions)"]
    C["Pleiades packages<br/>and configuration"] --> B
    B -->|signed with cosign| E["ghcr.io/nmd03/pleiades<br/>:latest, :dev, :1.0.0"]
    B --> D["Installer ISO"]
    D -->|Anaconda installs| F["Your machine"]
    E -->|bootc stages updates,<br/>signature checked| F
```

| | |
|---|---|
| **Atomic updates** | an update is a new image, prepared next to the running system and switched to on reboot; nothing breaks halfway |
| **Rollback** | the previous version stays on disk: one command or a boot menu entry brings it back |
| **Signed images** | every image is signed in CI, and installed systems refuse images without a valid signature |
| **Reproducible** | the system is code in git; a new machine is an ISO plus `pleiades-setup` |
| **Neutral defaults** | the image ships a working desktop without anyone's personal settings; yours live in your [dotfiles](getting-started/personal-config.md) |

## Built on

- [Fedora](https://fedoraproject.org) 45: packages, kernel and the
  `fedora-bootc` base image
- [bootc](https://bootc-dev.github.io/bootc/): image-based installs and updates
- [Universal Blue](https://universal-blue.org): `ujust` and the automatic
  update timers
- [negativo17](https://negativo17.org): multimedia codecs and video acceleration
- [Sway](https://swaywm.org), [greetd](https://git.sr.ht/~kennylevinsen/greetd),
  [gtklock](https://github.com/jovanlanik/gtklock),
  [kanshi](https://sr.ht/~emersion/kanshi/): the desktop

!!! tip "Telling people which distro you use"

    Technically it is **Fedora**: packages, kernel and `ID=fedora` all come
    from Fedora 45. When asking for help, mention that it is an
    **atomic/bootc** system, so nobody suggests `sudo dnf install` on the host.
