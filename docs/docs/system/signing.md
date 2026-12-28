---
icon: lucide/shield-check
---

# Signature verification

CI signs every image with [cosign](https://github.com/sigstore/cosign).
Installed systems check that signature **before** installing an update and
refuse images that aren't signed with the Pleiades key. HTTPS only proves an
image comes from ghcr.io; the signature proves it was built by the Pleiades
CI.

## How it works

| Part | Where |
|---|---|
| private key | repository secret `SIGNING_SECRET`, used by `.github/workflows/build.yml` |
| public key | [`cosign.pub`](https://github.com/NMD03/pleiades/blob/main/cosign.pub), shipped as `/etc/pki/containers/pleiades.pub` |
| where to fetch signatures | `/etc/containers/registries.d/pleiades.yaml` |
| rule: only signed Pleiades images | `/etc/containers/policy.json`, written by `build_files/signing.sh`: Fedora's rules plus ours; other registries stay allowed |

The check is done by bootc's container library itself; **cosign is not
needed** on the installed system. Signatures are stored per image digest, so
every tag that points to a signed image (e.g. a [release](releases.md)) is
covered.

## Is it switched on?

```bash
rpm-ostree status | grep -iE "ostree-(image-signed|unverified)"
```

| Shows | Meaning |
|---|---|
| `ostree-image-signed:docker://ghcr.io/nmd03/pleiades:…` | updates are checked |
| `ostree-unverified-registry:ghcr.io/nmd03/pleiades:…` | updates are **not** checked |

`sudo bootc status` alone shows only the image name; its JSON output has the
field: `sudo bootc status --format=json | jq '.status.booted.image.image'`
(`"signature": "containerPolicy"`).

## Switching it on

New installs check signatures from the start. An existing install, once:

1. Update to an image that contains the key (any image built since signature
   verification was added): `sudo bootc upgrade --apply`.
2. Switch to verified updates and reboot:

    ```bash
    sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:latest
    sudo reboot
    ```

From then on, an unsigned or wrongly signed image is refused:

```
Source image rejected: None of the signatures were accepted
```

## Checking an image by hand

With cosign (included in the image), from a checkout of the repository:

```bash
cosign verify --key cosign.pub ghcr.io/nmd03/pleiades:latest
```

## Changing the signing key

!!! danger "Order matters"

    Installed systems only accept the key they already have. Switching CI to
    a new key first would make every system refuse all further updates.

1. Add the **new** public key next to the old one (`keyPaths` with both keys
   in `build_files/signing.sh`) and publish an image still signed with the
   **old** key.
2. Let all systems update to it.
3. Switch the CI secret to the new key; later, remove the old public key.
