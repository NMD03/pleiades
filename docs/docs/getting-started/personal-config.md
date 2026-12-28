---
icon: lucide/user-cog
---

# Personal configuration

The image ships a **neutral, working setup**: keybindings, bar, lock screen,
settings windows, plain workspaces 1–10 and no apps started at login. Nothing
in it is specific to one person or one set of monitors.

Your own settings live in your home folder, where they **replace** the
system-wide ones. Keep them in a dotfiles repo, so `pleiades-setup` can apply
them on a new install.

## What goes where

| Personal setting | Your file | System default |
|---|---|---|
| workspace names, monitor assignments, app placement, apps started at login | `~/.config/sway/config` | `/etc/sway/config` |
| monitor layouts | `~/.config/kanshi/config` | none, see [Monitors](../desktop/monitors.md) |
| launcher entries | `~/.config/kickoff/commands` | `/etc/kickoff/commands` (empty); your file needs your own sway config, with `--from-file ~/.config/kickoff/commands` in `$menu` |
| Flatpak apps | `~/.config/pleiades/flatpaks` | `/usr/share/pleiades/flatpaks` |
| lock screen look | `~/.config/gtklock/style.css` | `/etc/xdg/gtklock/style.css` |
| status bar | `~/.config/i3status/config` | `/etc/xdg/i3status/config` |
| notifications | `~/.config/dunst/dunstrc` | `/etc/xdg/dunst/dunstrc` |
| editor | `~/.config/nvim` | plain Neovim |

!!! tip "Extend instead of copying"

    Your sway config can start from the system one and add to it:

    ```
    include /etc/sway/config

    # personal additions below
    workspace 1 output "Dell Inc. DELL P3425WE BF7SY54" eDP-1
    for_window [app_id="(?i)firefox"] move to workspace 2
    exec firefox
    ```

    Sway fills in variables like `$ws1` when it reads a line, so renaming
    workspaces needs a full config of your own instead. Files in
    `/etc/sway/config.d/` (e.g. the keyring and polkit setup) are loaded by
    the system config; keep an `include /etc/sway/config.d/*` in a full
    config of your own.

## A dotfiles repo for Pleiades

`pleiades-setup` expects a repo that is applied with `make`, for example with
[GNU Stow](https://www.gnu.org/software/stow/) (installed in the image):

```
dotfiles/
├── Makefile                      # runs stow for the folders below
├── CONFIG/                       # → ~/.config
│   ├── sway/config
│   ├── kanshi/config
│   ├── pleiades/flatpaks
│   └── distrobox/assemble.ini
└── HOME/                         # → ~
    └── dot-zshrc                 # stow --dotfiles: dot-zshrc → .zshrc
```

Then on a new install:

```bash
PLEIADES_DOTFILES=https://github.com/<you>/dotfiles pleiades-setup
```

!!! note "Changes to `/etc` survive updates"

    If you edit a file in `/etc` directly, updates keep your version (see
    [What survives updates](../system/updates.md#what-survives-updates)).
    Prefer your home folder: it never conflicts with the image.
