---
icon: lucide/boxes
---

# Distrobox

Pleiades keeps the host image small. Development tools and project
dependencies live in [distrobox](https://distrobox.it) containers: they share
your home folder, network and display with the host, but have their own
package manager (`dnf`, `apt`) and can be thrown away at any time.

!!! info "Not a sandbox"

    A box runs as your user and sees your whole home folder. It separates
    *dependencies*, not *permissions*.

## Default boxes

`pleiades-setup` creates these from `~/.config/distrobox/assemble.ini` in your
dotfiles:

| Box | Based on | Purpose |
|---|---|---|
| `fedora-dev` | `fedora:latest` + zsh, neovim, git, tmux, ripgrep, fd, eza | template for Fedora project boxes, saved as image `localhost/fedora` |
| `ubuntu-dev` | `ubuntu:24.04` + the same tools | template for Ubuntu project boxes, saved as `localhost/ubuntu` |
| `tools` | `fedora:latest` | tools you want to use on the host ([below](#tools-for-the-host)) |

```bash
distrobox list               # all boxes and their state
distrobox enter fedora-dev   # shell inside a box, leave with `exit`
```

## Project boxes

One box per project keeps dependencies apart. Start from a template, so your
shell and tools are already there:

=== "From the template image"

    ```bash
    distrobox create --name vulniverse --image localhost/fedora
    distrobox enter vulniverse
    sudo dnf install -y nodejs npm uv
    ```

    Use `localhost/ubuntu` for an Ubuntu box.

=== "Cloning the template box"

    Picks up everything installed in `fedora-dev` since the image was saved.
    The template must be stopped:

    ```bash
    distrobox stop fedora-dev
    distrobox create --name vulniverse --clone fedora-dev
    ```

=== "Reproducible (assemble.ini)"

    Add the box to `assemble.ini` in your dotfiles:

    ```ini
    [vulniverse]
    image=localhost/fedora
    additional_packages="nodejs npm uv"
    ```

    and create it with
    `distrobox assemble create --file ~/.config/distrobox/assemble.ini`.

| `distrobox create` option | Effect |
|---|---|
| `--home ~/boxes/<name>` | separate home folder: keeps the box's dotfiles and caches out of yours |
| `--additional-packages "a b"` | install packages while creating the box |
| `--init` | run systemd inside the box, for services like databases |

Remove a box (your files in `~` stay): `distrobox rm vulniverse`.

### Refreshing the templates

The template images are snapshots. Rebuild them now and then, so new boxes
start with current packages:

```bash
distrobox rm -f fedora-dev ubuntu-dev
podman rmi localhost/fedora localhost/ubuntu
pleiades-setup distrobox
```

Existing boxes are not affected; `ujust update` updates the packages inside
all boxes.

## Tools for the host

The `tools` box is for programs you want on the host without adding them to
the image.

1. Install inside the box:

    ```bash
    distrobox enter tools
    sudo dnf install -y httpie
    ```

2. Export (still inside the box):

    ```bash
    # command-line tool -> wrapper in ~/.local/bin on the host
    distrobox-export --bin /usr/bin/http --export-path ~/.local/bin

    # GUI app -> menu entry on the host
    distrobox-export --app gimp
    ```

3. Use it on the host like any other command. It runs inside `tools`, which
   starts automatically.

??? example "Listing, removing and one-off commands"

    ```bash
    distrobox-export --list-binaries -ep ~/.local/bin
    distrobox-export --list-apps
    distrobox-export --bin /usr/bin/http --export-path ~/.local/bin --delete
    distrobox-export --app gimp --delete

    distrobox enter tools -- http example.org   # without exporting
    ```

!!! tip "Keep tools reproducible"

    Tools installed by hand are lost when the box is recreated. Put them in
    `assemble.ini`:

    ```ini
    [tools]
    image=registry.fedoraproject.org/fedora:latest
    additional_packages="httpie"
    exported_bins="/usr/bin/http"
    exported_bins_path="~/.local/bin"
    ```

    then `distrobox assemble create --replace --file ~/.config/distrobox/assemble.ini --name tools`.

## When to use what

| Need | Use |
|---|---|
| desktop app | Flatpak (`flatpak install`, or your Flatpak list) |
| dependencies of one project | a project box |
| command-line tool you use everywhere | `tools` box + `distrobox-export --bin` |
| services for a project (database, cache) | [Podman](containers-and-vms.md) |
| system component (drivers, services, desktop) | the image itself ([Building](building.md)) |
