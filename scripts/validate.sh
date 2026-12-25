#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Checking shell script syntax..."
for f in scripts/*.sh; do bash -n "$f"; done
echo "  [OK] Shell syntax valid."

echo "[2/3] Validating all 6 Kustomize overlays..."
for env in dev qa perf uat pre-prod prod; do
  kubectl kustomize "k8s/overlays/${env}" > /dev/null
  echo "  [OK] k8s/overlays/${env}"
done

echo "[3/3] Checking Terraform syntax (Method 1)..."
if command -v terraform > /dev/null 2>&1; then
  terraform -chdir=terraform/method1-local-kind validate > /dev/null && echo "  [OK] terraform/method1-local-kind valid."
else
  echo "  [SKIP] terraform CLI not installed."
fi
