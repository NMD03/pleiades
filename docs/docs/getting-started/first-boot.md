---
icon: lucide/wand-sparkles
---

# First boot

`pleiades-setup` does the per-user setup in one go. Run it as your normal user
in the **local session** (not over SSH), then reboot:

```bash
pleiades-setup                 # all default steps
pleiades-setup --list          # show the steps
pleiades-setup incus podman    # only some steps

# with your own dotfiles (cloned to ~/.dotfiles and applied with `make`)
PLEIADES_DOTFILES=https://github.com/<you>/dotfiles pleiades-setup
```

Every step checks first and skips work that's already done, so it's safe to
run again.

## Steps

| Step | Default | What it does |
|---|---|---|
| `shell` | yes | makes zsh your login shell |
| `dotfiles` | yes | clones and applies your dotfiles, only with `PLEIADES_DOTFILES` |
| `flatpaks` | yes | installs your Flatpak apps |
| `incus` | yes | adds you to `incus-admin`, initialises Incus |
| `podman` | yes | enables the rootless Podman API for `podman compose` |
| `distrobox` | yes | creates your dev boxes from `assemble.ini` (from your dotfiles) |
| `backrest` | optional | backup UI, see [Backups](../system/backups.md) |
| `steam` | optional | installs Steam |

The sections below show what each step does, for doing it by hand.

## Shell

The image makes zsh the default shell for new users. Only if `echo $SHELL`
doesn't print `/usr/bin/zsh`:

```bash
sudo usermod -s /usr/bin/zsh "$USER"
```

## Dotfiles

The image ships **neutral defaults**; everything personal comes from a
dotfiles repo with a `Makefile` that links the files into place. See
[Personal configuration](personal-config.md) for what goes where.

```bash
git clone --recurse-submodules https://github.com/<you>/dotfiles ~/.dotfiles
make -C ~/.dotfiles
```

!!! note "Existing files"

    New users get files like `~/.zshrc` from `/etc/skel`. `pleiades-setup`
    moves them to `<file>.pre-pleiades` before `make`, because stow refuses
    to replace real files.

## Flatpak apps

```bash
install_pleiades_flatpak
```

Installs the apps listed in `~/.config/pleiades/flatpaks` (your own list, one
app ID per line, `#` comments), or the image default
(`/usr/share/pleiades/flatpaks`) if you have none.

??? info "Element: keyring access"

    If your list contains Element (`im.riot.Riot`), the script also lets it
    talk to the keyring. Electron doesn't detect the keyring on Sway, so
    start Element once with:

    ```bash
    flatpak run im.riot.Riot --password-store=gnome-libsecret
    ```

    Element remembers the setting.

## Incus

The root ID range Incus needs is shipped with the image (`/etc/subuid`,
`/etc/subgid`).

```bash
sudo usermod -aG incus-admin "$USER"
sudo incus admin init
```

The group membership takes effect after the reboot.

## Podman API

Enables the rootless Docker-compatible API, so `podman compose` (backed by
`docker-compose`) can run compose projects, including `develop: watch`:

```bash
systemctl --user enable --now podman.socket
```

## Distrobox

Needs `~/.config/distrobox/assemble.ini` from your dotfiles:

```bash
distrobox assemble create --file ~/.config/distrobox/assemble.ini
distrobox enter fedora-dev -- true && podman commit fedora-dev localhost/fedora
distrobox enter ubuntu-dev -- true && podman commit ubuntu-dev localhost/ubuntu
```

More in [Distrobox](../development/distrobox.md).

## Optional steps

=== "Backups"

    ```bash
    pleiades-setup backrest
    ```

    Installs the Backrest backup UI. See [Backups](../system/backups.md).

=== "Steam"

    ```bash
    pleiades-setup steam
    ```

    Installs Steam as a Flatpak (`com.valvesoftware.Steam`). Controller support
    comes from the `steam-devices` rules in the image. For Windows games,
    enable **Steam Play (Proton)** in Steam's settings. Needs Intel or AMD
    graphics.

## Reboot

```bash
systemctl reboot
```
