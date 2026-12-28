---
icon: lucide/monitor
---

# Desktop

Pleiades uses [Sway](https://swaywm.org), a tiling Wayland compositor: windows
are arranged side by side automatically and everything can be done from the
keyboard. `Super` is the main modifier key; see
[Keyboard shortcuts](shortcuts.md).

## Components

| Purpose | Program | Notes |
|---|---|---|
| Login | greetd + tuigreet | text login on the console, starts Sway |
| Window manager | Sway | config `/etc/sway/config`, yours in `~/.config/sway/config` |
| Session | sway-systemd | starts the graphical session, needed by desktop portals (file dialogs, screen sharing in Flatpak apps) |
| Lock screen | gtklock | styled like the login (`/etc/xdg/gtklock/style.css`) |
| Launcher | kickoff | `Super`+`Space` |
| Terminal | Alacritty | `Super`+`Enter` |
| Status bar | swaybar + i3status | CPU, RAM, network, battery, time, active WireGuard tunnels |
| Notifications | dunst | `Super`+`Shift`+`n` pauses them |
| Monitor layouts | kanshi, wdisplays | see [Monitors](monitors.md) |
| Audio | PipeWire, pavucontrol | `Super`+`Shift`+`a` |
| Passwords and keys | gnome-keyring | unlocked at login, used by apps for stored secrets |
| Admin prompts | mate-polkit | password dialog when an app needs admin rights |
| Power profiles | tuned, tuned-ppd | see below |
| Screenshots | grim + slurp | `Super`+`Shift`+`s`, region to the clipboard |
| Browser | Firefox | |

## Locking and suspend

| When | What happens |
|---|---|
| `Super`+`Ctrl`+`l` | screen locks |
| 10 s after locking | screens turn off; any key or mouse movement turns them on |
| 5 min after locking (no input) | the machine suspends |
| before any suspend (lid closed, `systemctl suspend`) | the screen locks first, so it never wakes up unlocked |
| idle while **unlocked** | nothing: no automatic lock, no suspend |

The lid behaviour itself comes from systemd-logind: closing the lid suspends,
except when an external monitor is connected (docked).

!!! tip "A different look for the lock screen"

    Copy `/etc/xdg/gtklock/style.css` to `~/.config/gtklock/style.css` and
    change it; gtklock prefers your file. Colours with 8 digits are
    `#AARRGGBB` there and in conky: opacity **first**.

## Power profiles

```bash
tuned-adm active                              # the active profile
sudo tuned-adm profile powersave              # or balanced, throughput-performance
```

`powersave` gives a laptop noticeably longer battery life;
`throughput-performance` is for compiling, VMs and builds.

## Notifications

dunst shows notifications at the top right. `Super`+`Shift`+`n` pauses them
(and resumes); notifications from the system itself, such as volume and
brightness, are always shown.

## Settings windows

| Shortcut | Opens |
|---|---|
| `Super`+`Shift`+`a` | **pavucontrol**: devices, volume per app, default input and output, headset profiles |
| `Super`+`Shift`+`d` | **wdisplays**: arrange screens with the mouse |

Both open as small, floating windows. For quick checks in a terminal:
`wpctl status` and `pw-top`.
