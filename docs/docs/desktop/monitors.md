---
icon: lucide/monitor-smartphone
---

# Monitors

Two tools handle screens:

- **Sway** shows windows and workspaces on every connected screen.
- **kanshi** watches for monitors being plugged in or removed and applies a
  saved layout (a *profile*) for exactly that combination of screens.

The shortcuts for screens are listed in
[Keyboard shortcuts](shortcuts.md#screens).

## Plugging in a monitor

A new monitor **extends** the desktop:

- if a kanshi profile matches the connected screens, its layout is applied:
  position, resolution, scale, screens switched off;
- otherwise Sway turns the new screen on next to the existing ones, at its
  preferred resolution.

Move workspaces onto it with `Super`+`Ctrl`+`Shift`+arrow. A workspace lives on
one screen: switching to it moves the focus to that screen.

## Mirroring

`Super`+`Shift`+`p` shows the focused screen fullscreen on the other screen
(`pleiades-mirror`, using `wl-mirror`). You keep working on your screen; the
other one shows the same content, scaled to fit. Press it again, or close the
mirror window, to stop.

```bash
pleiades-mirror eDP-1 HDMI-A-1   # choose both screens explicitly
```

!!! note

    While mirroring, the target screen is covered by the mirror window and
    can't be used for other windows.

## Arranging screens with the mouse

`Super`+`Shift`+`d` opens **wdisplays**: drag screens into position, set
resolution, scale and rotation, then press **Apply**.

!!! warning "Not permanent"

    A wdisplays layout lasts until the next login or until kanshi applies a
    profile. To keep it, save it as a kanshi profile: wdisplays shows the
    names, modes, positions and scales to copy.

## Saving a layout (kanshi)

The image ships **no** profiles; kanshi only runs once
`~/.config/kanshi/config` exists. Keep it in your
[dotfiles](../getting-started/personal-config.md).

1. Connect and arrange the screens (e.g. with wdisplays), then list them:

    ```bash
    swaymsg -t get_outputs
    ```

    Use the full name in quotes, e.g. `"Dell Inc. DELL P3425WE BF7SY54"`,
    not the connector (`DP-2`), so the profile works on any port. The laptop
    screen is usually `eDP-1`.

2. Add a profile to `~/.config/kanshi/config`:

    ```
    profile desk {
        output "Dell Inc. DELL P3425WE BF7SY54" enable mode 3440x1440@59.973Hz position 0,0 scale 1
        output eDP-1 enable mode 1920x1200@60.003Hz position 760,1440 scale 1
    }

    profile mobile {
        output eDP-1 enable mode 1920x1200@60.003Hz position 0,0 scale 1
    }
    ```

    A profile only applies when **exactly** these screens are connected.
    `position` is in logical pixels (after scaling); `output <name> disable`
    switches a screen off in that profile.

3. Apply it:

    ```bash
    kanshictl reload
    ```

!!! tip "Pin workspaces to screens"

    kanshi only manages layouts. To open a workspace on a particular screen,
    add to your sway config (the first connected screen in the list wins):

    ```
    workspace 1 output "Dell Inc. DELL P3425WE BF7SY54" eDP-1
    ```

## Troubleshooting

| Problem | Fix |
|---|---|
| New monitor stays black | `swaymsg -t get_outputs`: is it `active`? Turn it on with `swaymsg output <name> enable` |
| Wrong layout | names in the profile must match `swaymsg -t get_outputs` exactly; then `kanshictl reload` |
| No layout applied at all | run `kanshi` in a terminal to see config errors |
| Mirror shortcut does nothing | only one screen connected, or `wl-mirror` missing (`command -v wl-mirror`) |
