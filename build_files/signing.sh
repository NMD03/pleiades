#!/usr/bin/bash
# Only accept Pleiades images signed with our cosign key (cosign.pub, copied to
# /etc/pki/containers/pleiades.pub). Starts from Fedora's default policy and
# adds our rule. The default becomes "reject", because bootc refuses to enforce
# signatures with an accept-all default; other registries and local images
# stay allowed through the "" entries.
# Enforced once a system runs: bootc switch --enforce-container-sigpolicy ...
set -ouex pipefail

POLICY=/etc/containers/policy.json

jq '[{ type: "insecureAcceptAnything" }] as $accept
    | .default = [{ type: "reject" }]
    | reduce ("docker", "docker-daemon", "docker-archive", "atomic", "dir", "oci",
              "oci-archive", "containers-storage", "tarball") as $t
        (.; .transports[$t][""] = $accept)
    | .transports.docker["ghcr.io/nmd03/pleiades"] = [{
        type: "sigstoreSigned",
        keyPath: "/etc/pki/containers/pleiades.pub",
        signedIdentity: { type: "matchRepository" }
    }]' /usr/share/containers/policy.json > "$POLICY"

# fail the build if the key or the rule is missing
test -s /etc/pki/containers/pleiades.pub
jq -e '.transports.docker["ghcr.io/nmd03/pleiades"][0].type == "sigstoreSigned"' "$POLICY"
