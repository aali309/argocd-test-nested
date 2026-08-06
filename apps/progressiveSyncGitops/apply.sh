#!/usr/bin/env bash
# Enable Progressive Sync, then apply the progressive-sync GitOps test resources.
# Preferred over a bare recursive apply so app1/app2/app3 workloads stay Git-synced by the ApplicationSet.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARGOCD_NS="${ARGOCD_NS:-openshift-gitops}"
ARGOCD_NAME="${ARGOCD_NAME:-openshift-gitops}"

echo "Progressive Sync GitOps test"
echo "============================"
echo "Argo CD: ${ARGOCD_NS}/${ARGOCD_NAME}"
echo

if ! command -v kubectl &>/dev/null; then
  echo "kubectl is required"
  exit 1
fi

if ! kubectl cluster-info &>/dev/null; then
  echo "Cannot reach the cluster. Run oc login / configure kubeconfig first."
  exit 1
fi

echo "1) Enabling Progressive Sync on Argo CD..."
# Patch merges safely and does not wipe other applicationSet fields (resources, webhook, etc.).
kubectl -n "${ARGOCD_NS}" patch argocd "${ARGOCD_NAME}" --type merge -p '{
  "spec": {
    "applicationSet": {
      "env": [
        {
          "name": "ARGOCD_APPLICATIONSET_CONTROLLER_ENABLE_PROGRESSIVE_SYNCS",
          "value": "true"
        }
      ]
    }
  }
}'

echo "2) Waiting for ApplicationSet controller to pick up the flag..."
kubectl -n "${ARGOCD_NS}" rollout status deploy/openshift-gitops-applicationset-controller --timeout=120s

echo "3) Applying namespaces, RBAC, and ApplicationSet..."
kubectl apply -f "${SCRIPT_DIR}/enable-progressive-sync.yaml"
kubectl apply -f "${SCRIPT_DIR}/namespace.yaml"
kubectl apply -f "${SCRIPT_DIR}/clusterrolebinding.yaml"
kubectl apply -f "${SCRIPT_DIR}/appsetGitops.yaml"

echo
echo "Done. Open Project openshift-gitops → ApplicationSets → progressive-sync-apps → Applications"
echo "Child apps: app1-dev (step 1) → app2-staging (step 2) → app3-prod (step 3)"
