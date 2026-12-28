---
icon: lucide/keyboard
---

# Keyboard shortcuts

`Super` is the Windows/command key (`$mod` in the sway config). Directions
work with the arrow keys or with `h` `j` `k` `l` (left, down, up, right).

## Essentials

| Shortcut | Action |
|---|---|
| `Super`+`Enter` | terminal (Alacritty) |
| `Super`+`Space` | launcher (kickoff) |
| `Super`+`Shift`+`q` | close the focused window |
| `Super`+`Ctrl`+`l` | lock the screen |
| `Super`+`Shift`+`c` | reload the sway config |
| `Super`+`Shift`+`e` | log out (ends Sway, back to the login) |

## Windows

| Shortcut | Action |
|---|---|
| `Super`+arrow / `h` `j` `k` `l` | focus the window in that direction |
| `Super`+`Shift`+arrow / `h` `j` `k` `l` | move the window in that direction |
| `Super`+`f` | fullscreen |
| `Super`+`Shift`+`Space` | toggle floating |
| `Super`+`Ctrl`+`Space` | switch focus between tiled and floating windows |
| `Super`+`r` | resize mode: arrows / `h` `j` `k` `l` resize, `Enter` or `Esc` leaves |
| `Super`+`a` | focus the parent container |

Floating windows can be dragged with `Super` held down; `Super`+right mouse
button resizes them.

## Layouts

| Shortcut | Action |
|---|---|
| `Super`+`b` | split the next window horizontally |
| `Super`+`v` | split the next window vertically |
| `Super`+`e` | toggle between horizontal and vertical split |
| `Super`+`s` | stacked layout |
| `Super`+`w` | tabbed layout |

## Workspaces

| Shortcut | Action |
|---|---|
| `Super`+`1` … `Super`+`0` | switch to workspace 1–10 |
| `Super`+`Shift`+`1` … `0` | move the focused window to workspace 1–10 |
| `Super`+`Shift`+`-` | move the window to the scratchpad (hidden) |
| `Super`+`-` | show / hide the scratchpad window |

## Screens

| Shortcut | Action |
|---|---|
| `Super`+`Ctrl`+arrow | focus the screen in that direction |
| `Super`+`Ctrl`+`Shift`+arrow | move the current workspace to that screen |
| `Super`+`Shift`+`m` | move the focused window to the next screen |
| `Super`+`Shift`+`p` | mirror the focused screen onto the other one; again to stop |
| `Super`+`Shift`+`d` | arrange screens with the mouse (wdisplays) |

See [Monitors](monitors.md).

## System and utilities

| Shortcut | Action |
|---|---|
| `Super`+`Shift`+`s` | screenshot of a region, to the clipboard |
| `Super`+`Shift`+`n` | pause / resume notifications |
| `Super`+`Shift`+`a` | audio settings (pavucontrol) |
| volume keys, mute, mic mute | volume with an on-screen notification (also while locked) |
| brightness keys | screen brightness (also while locked) |

!!! tip "Changing shortcuts"

    Shortcuts are `bindsym` lines in the sway config. Put your own in
    `~/.config/sway/config`, then `Super`+`Shift`+`c`. See
    [Personal configuration](../getting-started/personal-config.md).
