#!/usr/bin/bash
# Only accept Pleiades images signed with our cosign key (cosign.pub, copied to
# /etc/pki/containers/pleiades.pub). Adds a rule to the base image's policy
# instead of replacing it, so its rules (e.g. ghcr.io/ublue-os) stay intact.
# Enforced once a system runs: bootc switch --enforce-container-sigpolicy ...
set -ouex pipefail

POLICY=/etc/containers/policy.json

jq '.transports.docker["ghcr.io/nmd03/pleiades"] = [{
        type: "sigstoreSigned",
        keyPath: "/etc/pki/containers/pleiades.pub",
        signedIdentity: { type: "matchRepository" }
    }]' "$POLICY" > "$POLICY.new"
mv "$POLICY.new" "$POLICY"

# fail the build if the key or the rule is missing
test -s /etc/pki/containers/pleiades.pub
jq -e '.transports.docker["ghcr.io/nmd03/pleiades"][0].type == "sigstoreSigned"' "$POLICY"
