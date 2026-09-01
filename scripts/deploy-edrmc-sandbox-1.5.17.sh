#!/usr/bin/env bash
# Deploy EDRMC social registry 1.5.17 to sandbox dev cluster and upgrade changed modules.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export KUBECONFIG="${KUBECONFIG:-${ROOT}/dev (1).yaml}"

IMAGE="${IMAGE:-openg2p/openg2p-social-registry-edrmc:1.5.17}"
NS="${NS:-edrmc}"
DEPLOY="${DEPLOY:-social-registry-odoo}"
MODULES="${MODULES:-g2p_edrmc_location_access,g2p_registration_portal_woreda_filter,g2p_edrmc,g2p_returnee}"

echo "Kubeconfig: ${KUBECONFIG}"
echo "Image: ${IMAGE}"
kubectl get ns "${NS}" >/dev/null

echo "Updating deployment image..."
kubectl -n "${NS}" set image "deploy/${DEPLOY}" odoo="${IMAGE}"

echo "One-shot module upgrade on pod start..."
kubectl -n "${NS}" set env "deploy/${DEPLOY}" \
  ODOO_SKIP_MODULES_UPDATE=no \
  ODOO_UPDATE_MODULES="${MODULES}"

echo "Rolling out..."
kubectl -n "${NS}" rollout restart "deploy/${DEPLOY}"
kubectl -n "${NS}" rollout status "deploy/${DEPLOY}" --timeout=600s

echo "Restoring skip-modules-update (production default)..."
kubectl -n "${NS}" set env "deploy/${DEPLOY}" \
  ODOO_SKIP_MODULES_UPDATE=yes \
  ODOO_UPDATE_MODULES-

echo "Done."
