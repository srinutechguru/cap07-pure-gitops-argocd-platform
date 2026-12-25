#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-}"
NEW_TAG="${2:-}"

if [[ -z "${ENV}" || -z "${NEW_TAG}" ]]; then
  echo "Usage: ./scripts/promote.sh <dev|qa|perf|uat|pre-prod|prod> <image-tag>"
  exit 1
fi

echo "[PROMOTE] Updating k8s/overlays/${ENV} to tag ${NEW_TAG}..."
cd "k8s/overlays/${ENV}"
kustomize edit set image "nginxinc/nginx-unprivileged=nginxinc/nginx-unprivileged:${NEW_TAG}"
echo "[OK] Updated k8s/overlays/${ENV}/kustomization.yaml — commit and push to main for ArgoCD to sync."
