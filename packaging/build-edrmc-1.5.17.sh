#!/usr/bin/env bash
# Build + push EDRMC Social Registry image from packages/edrmc-social-registry/1.5.17.txt
# Mirrors .github/workflows/package_docker.yml for local use.
# Usage: from repo root: ./packaging/build-edrmc-1.5.17.sh
#    or:  cd packaging && ./build-edrmc-1.5.17.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
PKG="packages/edrmc-social-registry/1.5.17.txt"
if [ ! -f "$PKG" ]; then
  echo "Missing $PKG" >&2
  exit 1
fi
IMAGE_ID=$(sed -n '1p' "$PKG")
IMAGE_ID=${IMAGE_ID#"#!"}
ODOO_BASE_VERSION=$(sed -n '2p' "$PKG")
ODOO_BASE_VERSION=${ODOO_BASE_VERSION#"#!"}
MODULES_TO_REMOVE=""
if sed -n '3p' "$PKG" | grep -q '^#!'; then
  MODULES_TO_REMOVE=$(sed -n '3p' "$PKG")
  MODULES_TO_REMOVE=${MODULES_TO_REMOVE#"#!"}
fi
./package.sh "$PKG"
docker build . \
  --build-arg "BASE_VERSION=${ODOO_BASE_VERSION}" \
  --build-arg "MODULES_TO_REMOVE=${MODULES_TO_REMOVE}" \
  --file Dockerfile \
  --tag "${IMAGE_ID}"
echo "Built ${IMAGE_ID}"
if docker push "${IMAGE_ID}"; then
  echo "Pushed ${IMAGE_ID}"
else
  USER_NS="${DOCKER_USER:-asierneb}"
  FALLBACK="${USER_NS}/$(echo "${IMAGE_ID}" | cut -d'/' -f2)"
  echo "Push to ${IMAGE_ID} failed; tagging and pushing ${FALLBACK}" >&2
  docker tag "${IMAGE_ID}" "${FALLBACK}"
  docker push "${FALLBACK}"
  echo "Pushed ${FALLBACK}"
fi
