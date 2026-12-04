#!/usr/bin/env bash
# Runs `puppet apply` inside a Debian container that controls the host's Docker.
# Exit code 0 = no changes, 2 = changes applied (both are success).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="snippetbin-puppet:local"

if ! docker image inspect "$IMAGE" > /dev/null 2>&1; then
  echo ">> Building Puppet runner image (first run only)..."
  docker build -t "$IMAGE" "$ROOT/puppet"
fi

mkdir -p "$ROOT/puppet/state"

set +e
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$ROOT/puppet/manifests:/etc/puppet-code/manifests:ro" \
  -v "$ROOT/puppet/modules:/etc/puppet-code/modules:ro" \
  -v "$ROOT/puppet/state:/opt/snippetbin" \
  "$IMAGE" \
  puppet apply --detailed-exitcodes \
    --modulepath=/etc/puppet-code/modules \
    /etc/puppet-code/manifests/site.pp
rc=$?
set -e

if [ "$rc" -eq 0 ] || [ "$rc" -eq 2 ]; then
  exit 0
fi
echo "Puppet failed with exit code $rc" >&2
exit "$rc"
