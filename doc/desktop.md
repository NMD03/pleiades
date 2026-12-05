# Desktop Environment

Sway is used as desktop environment using the following additional software:

- kanshi (display arrangement)
- kickoff (app launcher)
- alacritty (default terminal)
- dunst (notification service)
- gtklock (lock screen, tuigreet look: `/etc/xdg/gtklock/style.css`, override in `~/.config/gtklock/style.css`; `$mod+Ctrl+l`, screen off 10 s after locking, suspend after 5 min if still locked, locks before suspend)
- greetd + tuigreet (login manager)
- firefox (default browser)
- grim (screenshots)
- brightnessctl (adjusting brigthness)
- pavucontrol (audio: devices, volume per app, input/output, headset profiles; `$mod+Shift+a`)
- wdisplays (arrange screens with the mouse; `$mod+Shift+d`, see [monitors.md](./monitors.md))
- mate-polkit (password dialog for admin actions, started from `/etc/sway/config.d/50-polkit-agent.conf`)
- tuned-ppd (power profiles: `powerprofilesctl list`, `powerprofilesctl set power-saver|balanced|performance`)

## Start GUI session

`greetd` starts the graphical session after boot -> `systemctl enable greetd.service`

## Config

The image ships a neutral, working Sway setup (`/etc/sway/config`): keybindings,
bar, lock screen, settings windows, plain workspaces 1-10, no apps at login.

Everything personal goes into your own config, which replaces the system one:

| Personal | Where |
|---|---|
| workspace names, monitor assignments, app placement and autostart | `~/.config/sway/config` |
| monitor layouts | `~/.config/kanshi/config` ([monitors.md](./monitors.md)) |
| launcher entries | `~/.config/kickoff/commands` |
| Flatpak apps | `~/.config/pleiades/flatpaks` ([first_boot.md](./first_boot.md)) |
| editor (Neovim) | `~/.config/nvim` |

Keeping these in a dotfiles repo lets `pleiades-setup` apply them on a new
install (`PLEIADES_DOTFILES=<git url>`).

## Monitors

See [monitors.md](./monitors.md) for external monitors, mirroring and the most important shortcuts.
