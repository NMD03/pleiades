---
icon: lucide/hammer
---

# Building the image

The image is defined in the
[repository](https://github.com/NMD03/pleiades) and built by GitHub Actions.
Building locally is useful to test changes before pushing them.

## Repository layout

| Path | Contents |
|---|---|
| `Containerfile` | starts from `ghcr.io/ublue-os/base-main`, copies `system_files/`, runs the build scripts, checks the result with `bootc container lint` |
| `build_files/` | build scripts: `packages.sh` (packages, services), `desktop.sh` (Sway desktop, Rust tools), `signing.sh` (signature policy), `os-release.sh` (branding) |
| `system_files/` | files copied into the image as they are, e.g. `etc/sway/config`, `usr/bin/pleiades-setup` |
| `disk_config/` | settings for the installer ISO (`iso.toml`) and disk images (`disk.toml`) |
| `docs/` | this documentation (Zensical) |
| `.github/workflows/` | `build.yml` (image), `build-disk.yml` (ISO), `release.yml` (releases), `docs.yml` (this site) |

## Adding a package

Add it to the list in `build_files/packages.sh` (system tools) or
`build_files/desktop.sh` (desktop), with a short comment saying why:

```bash
LAYERED_PACKAGES=(
    ...
    socat # with bubblewrap: Claude Code `/sandbox` on Linux
)
```

To enable a service, add a `systemctl enable` line in the same script.

!!! tip "Optional packages aren't installed"

    The scripts install with `--setopt=install_weak_deps=False`: packages a
    program merely *recommends* are left out. If something is missing at
    runtime, add it explicitly (e.g. `sway-systemd` for sway).

## Building locally

Needs `podman` and [`just`](https://just.systems); disk images also need
`sudo`.

| Command | Result |
|---|---|
| `just build localhost/pleiades dev` | container image `localhost/pleiades:dev` |
| `just build-iso localhost/pleiades dev` | installer ISO from that image: `output/bootiso/install.iso` |
| `just rebuild-iso localhost/pleiades dev` | both: build the image, then the ISO |
| `just build-qcow2` / `just run-vm-qcow2` | VM disk image / start it in a local VM |
| `just lint` | shellcheck on all `*.sh` files (not the scripts in `system_files/usr/bin/`) |
| `just clean` | remove build output (including `output/`) |

!!! info "The tag in ISOs"

    The installed system follows `ghcr.io/nmd03/pleiades:<tag>` with the tag
    you built the ISO with. Build ISOs with
    `latest` or `dev`: dated and release tags are published too, but get no
    regular updates, and with an unpublished tag updates fail.

To boot a local image on an installed system, see
[Testing a local build](../system/updates.md#testing-a-local-build).

## CI and branches

| Branch / event | Builds | Publishes |
|---|---|---|
| push to `dev` | image | `:dev`, `:dev.YYYYMMDD`, signed |
| push to `main`, daily | image | `:latest`, `:YYYYMMDD`, signed |
| pull request | image | nothing (validation only) |
| tag `vX.Y.Z` | nothing | version tags on the tested image, see [Releases](../system/releases.md) |

Work on `dev`, test the `:dev` image, then merge into `main` with a pull
request.

!!! warning "Don't rebase `main`"

    Rebasing `main` onto `dev` creates copies of the commits with new IDs,
    and the next pull request from `dev` conflicts everywhere. Merge instead.

## The documentation

The site is built with [Zensical](https://zensical.org) from `docs/docs/`.
Preview it locally:

```bash
cd docs
uv run zensical serve        # http://localhost:8009
```

Pushes to `main` that change `docs/` publish it to GitHub Pages.
