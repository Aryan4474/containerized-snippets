#!/usr/bin/env bash
# Removes everything: Puppet-managed app containers first, then Terraform resources.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

docker rm -f pastebin_frontend pastebin_backend > /dev/null 2>&1 || true
cd "$ROOT/terraform"
terraform destroy -auto-approve
