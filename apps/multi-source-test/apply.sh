#!/usr/bin/env bash
# Apply the multi-source Application (openshift-gitops) for Sources UI testing.
# Workload manifests under source-main/ are synced from Git — push them to main first.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARGOCD_NS="${ARGOCD_NS:-openshift-gitops}"

echo "Multi-source Application test"
echo "============================="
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

echo "Applying namespace + Application..."
kubectl apply -f "${SCRIPT_DIR}/namespace.yaml"
kubectl apply -f "${SCRIPT_DIR}/application.yaml"

echo
echo "Waiting briefly for reconcile..."
sleep 5

echo
echo "Application:"
kubectl get application multi-source-app -n "${ARGOCD_NS}" -o wide 2>/dev/null || true

echo
echo "Sources (targetRevision):"
kubectl get application multi-source-app -n "${ARGOCD_NS}" \
  -o jsonpath='{range .spec.sources[*]}{.path}{"  revision="}{.targetRevision}{"\n"}{end}' 2>/dev/null || true

echo
echo "UI: Project openshift-gitops → Applications → multi-source-app → Sources"
echo "Expected revisions: main | my-annotated-tag | multiSource"
echo
echo "Note: source-main must exist on GitHub main. If that source is Missing, commit and push this folder first."
