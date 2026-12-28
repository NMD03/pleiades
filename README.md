# Pleiades

<p align="center">
  <!-- #gh-*-mode-only follows the GitHub theme; <picture> would follow the OS theme -->
  <img alt="Pleiades logo" src="./docs/docs/images/pleiades_logo_light.png#gh-light-mode-only" width="400">
  <img alt="Pleiades logo" src="./docs/docs/images/pleiades_logo_dark.png#gh-dark-mode-only" width="400">
</p>

Pleiades is a Fedora-based immutable Linux workstation, built as a signed
container image ([bootc](https://bootc-dev.github.io/bootc/)) around the Sway
Wayland compositor and a terminal-centric development setup. It updates
atomically and can always roll back to the previous version.

**Documentation: <https://nmd03.github.io/pleiades/>**

## Quick start

1. Get the installer ISO and install it:
   [Installation](https://nmd03.github.io/pleiades/getting-started/installation/)
2. Run the per-user setup:
   [First boot](https://nmd03.github.io/pleiades/getting-started/first-boot/)

   ```bash
   PLEIADES_DOTFILES=https://github.com/<you>/dotfiles pleiades-setup
   ```

3. Learn the desktop:
   [Keyboard shortcuts](https://nmd03.github.io/pleiades/desktop/shortcuts/)

## How it's built

The [`Containerfile`](./Containerfile) starts from Universal Blue's Fedora-based
`ghcr.io/ublue-os/base-main` image, copies the defaults from
[`system_files/`](./system_files/) and runs the scripts in
[`build_files/`](./build_files/). [GitHub Actions](./.github/workflows/build.yml)
builds and signs the image and publishes it to
[ghcr.io/nmd03/pleiades](https://github.com/NMD03/pleiades/pkgs/container/pleiades).
Installed systems update from there with signature verification.

See [Building the image](https://nmd03.github.io/pleiades/development/building/)
for the repository layout and local builds. The documentation's source is in
[`docs/`](./docs/) ([Zensical](https://zensical.org)).
