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
| `Containerfile` | starts from `quay.io/fedora/fedora-bootc`, copies `system_files/`, runs the build scripts, checks the result with `bootc container lint` |
| `build_files/` | build scripts: `base.sh` (hardware support, codecs, fonts, Flatpak, updates), `packages.sh` (packages, services), `desktop.sh` (Sway desktop, Rust tools), `signing.sh` (signature policy), `os-release.sh` (branding) |
| `system_files/` | files copied into the image as they are, e.g. `etc/sway/config`, `usr/bin/pleiades-setup` |
| `disk_config/` | settings for the installer ISO (`iso.toml`) and disk images (`disk.toml`) |
| `docs/` | this documentation (Zensical) |
| `.github/workflows/` | `build.yml` (image), `build-disk.yml` (ISO), `release.yml` (releases), `docs.yml` (this site), `fedora-release.yml` (reports new Fedora versions) |

## Adding a package

Add it to the list in `build_files/packages.sh` (system tools),
`build_files/desktop.sh` (desktop) or `build_files/base.sh` (hardware), with a short comment saying why:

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

## Upgrading to a new Fedora version

The Fedora version is fixed in the `Containerfile`, so it never changes by
itself. A weekly workflow opens an issue when a newer stable version is out.
Fedora supports each version for about 13 months.

1. On a new branch, raise the version in the `Containerfile`:

    ```dockerfile
    FROM quay.io/fedora/fedora-bootc:46
    ```

2. Run `just build localhost/pleiades dev` and fix packages that were renamed
   or removed. Search the docs and `build_files/` for the old version number.
3. Merge into `dev` with a pull request and test the `:dev` image.
4. Merge into `main`. Installed systems get the new version as a normal update;
   `sudo bootc rollback` returns to the old one.

!!! warning "Only use released versions"

    The tag of the next version exists before its release and is a development
    version until then.

## The documentation

The site is built with [Zensical](https://zensical.org) from `docs/docs/`.
Preview it locally:

```bash
cd docs
uv run zensical serve        # http://localhost:8009
```

Pushes to `main` that change `docs/` publish it to GitHub Pages.
