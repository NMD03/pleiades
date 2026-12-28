---
icon: lucide/tag
---

# Releases

A release gives a **tested** image a version number, e.g. `1.0.0`. The image
is not rebuilt: the release workflow adds the version as a tag to the image
that was already built, signed and tested, so `:1.0.0` is exactly what ran on
the test machine.

| Tag | Meaning |
|---|---|
| `1.0.0` | this exact image, forever |
| `1.0` | the newest `1.0.x`: fixes, no big changes |

Systems following `latest` or `dev` are not affected by releases; only
systems pinned to a version tag use them.

## Creating a release

1. **Merge into `main`** and wait for the *Build container image* workflow:
   it publishes and signs `:latest`.
2. **Test that image** on a test machine and note its digest:

    ```bash
    sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:latest
    sudo reboot
    sudo bootc status          # Digest: sha256:…
    ```

3. **Tag and push** (the tag is signed with your GPG key):

    ```bash
    git switch main && git pull
    git tag -s v1.0.0 -m "Pleiades 1.0.0"
    git push origin v1.0.0
    ```

4. The **Release** workflow then
    - takes the image currently at `:latest`,
    - checks its signature,
    - adds the tags `1.0.0` and `1.0`,
    - creates the GitHub release with the digest, the pinning command and
      the generated changelog.

5. **Compare** the digest in the release notes with the one from step 2.

!!! warning "The daily build"

    `:latest` is rebuilt every day at 10:05 UTC. If that happens between
    testing and tagging, the release would contain an untested image. If the
    digests differ: delete the release and its tags, then run the workflow by
    hand (**Actions → Release → Run workflow**) with `tag = v1.0.0` and
    `source = sha256:<tested digest>`.

## Versions

`vMAJOR.MINOR.PATCH`:

- **major**: big changes (new Fedora version, different desktop)
- **minor**: new features, packages, behaviour changes
- **patch**: fixes only

## Pinning a system to a release

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/nmd03/pleiades:1.0
```

`:1.0` still receives patch releases; `:1.0.0` never changes.
