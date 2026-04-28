#!/usr/bin/env bash
# Push the local bundle/ as an imgpkg OCI image.
# Usage: ./scripts/publish-bundle.sh your.registry.example.com/project/tanzu-platform-sample:0.1.0
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUNDLE_IMAGE="${1:-}"
if [[ -z "${BUNDLE_IMAGE}" ]]; then
  echo "Usage: $0 <registry/<repo>:<tag>" >&2
  exit 1
fi
if ! command -v imgpkg >/dev/null; then
  echo "imgpkg not found. Install: https://carvel.dev/#whole-suite" >&2
  exit 1
fi
echo "Pushing ${BUNDLE_IMAGE} from ${root}/bundle ..."
imgpkg push -b "${BUNDLE_IMAGE}" -f "${root}/bundle"
cat <<EOF

Update carvel/supervisor-service-v0.1.0.yaml:
  set spec.template.spec.fetch[0].imgpkgBundle.image to the pushed reference (use digest if possible).
Then register the YAML with vCenter (Workload Management -> Services) or:
  govc namespace.service.create -spec-type=carvel carvel/supervisor-service-v0.1.0.yaml
EOF
