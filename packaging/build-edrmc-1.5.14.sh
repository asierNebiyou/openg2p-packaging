#!/usr/bin/env bash
# Build EDRMC Social Registry image as defined in packages/edrmc-social-registry/1.5.14.txt
# Mirrors .github/workflows/package_docker.yml (local; no push).
# Usage: from repo root: ./packaging/build-edrmc-1.5.14.sh
#    or:  cd packaging && ./build-edrmc-1.5.14.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
PKG="packages/edrmc-social-registry/1.5.14.txt"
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
