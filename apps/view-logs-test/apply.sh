#!/usr/bin/env bash
# Apply the Application Logs UI test app (openshift-gitops).
# Manifests under manifests/ are synced from Git — push to main first.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARGOCD_NS="${ARGOCD_NS:-openshift-gitops}"

echo "Application Logs UI test"
echo "========================"
echo "Argo CD namespace: ${ARGOCD_NS}"
echo

if ! command -v kubectl &>/dev/null; then
  echo "kubectl is required"
  exit 1
fi

if ! kubectl cluster-info &>/dev/null; then
  echo "Cannot reach the cluster. Run oc login / configure kubeconfig first."
  exit 1
fi

if ! kubectl get namespace "${ARGOCD_NS}" &>/dev/null; then
  echo "Namespace ${ARGOCD_NS} not found."
  exit 1
fi

echo "Applying Application (manifests sync from Git)..."
kubectl apply -f "${SCRIPT_DIR}/application.yaml"

echo
echo "Waiting briefly for reconcile..."
sleep 8

echo
echo "Application:"
kubectl get application view-logs-app -n "${ARGOCD_NS}" -o wide 2>/dev/null || true

echo
echo "Pods in view-logs-test:"
kubectl get pods -n view-logs-test -o wide 2>/dev/null || echo "(namespace not ready yet — wait for sync)"

echo
echo "UI: Project openshift-gitops → Applications → view-logs-app → Logs"
echo "Expect Pod dropdown with Deployment/STS/Job/CronJob/DaemonSet/bare Pod pods"
echo "and Container dropdown with api/worker/init-setup (and others per pod)."
echo
echo "Note: manifests must exist on GitHub main. Commit and push this folder if sync is Missing."
