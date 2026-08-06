# Progressive Sync (RollingSync) test for OpenShift GitOps console

## One command (recommended)

```bash
chmod +x apps/progressiveSyncGitops/apply.sh
./apps/progressiveSyncGitops/apply.sh
```

This:

1. Enables Progressive Sync on `openshift-gitops` Argo CD
2. Waits for the ApplicationSet controller rollout
3. Applies namespaces, RBAC, and the `progressive-sync-apps` ApplicationSet

## Or: kubectl apply the folder

```bash
kubectl apply -f apps/progressiveSyncGitops/enable-progressive-sync.yaml
kubectl apply -f apps/progressiveSyncGitops/namespace.yaml
kubectl apply -f apps/progressiveSyncGitops/clusterrolebinding.yaml
kubectl apply -f apps/progressiveSyncGitops/appsetGitops.yaml
```

`enable-progressive-sync.yaml` turns on:

`ARGOCD_APPLICATIONSET_CONTROLLER_ENABLE_PROGRESSIVE_SYNCS=true`

Without that, RollingSync still creates Applications, but the console will not show Progressive Sync step groups (`status.applicationStatus` stays empty).

### Caution with recursive apply

```bash
kubectl apply -f apps/progressiveSyncGitops/
```

also applies `app1/`, `app2/`, `app3/` workloads directly. Prefer `./apply.sh` so those stay synced by the ApplicationSet from Git.

## UI

Project: **openshift-gitops** → **ApplicationSets** → **progressive-sync-apps** → **Applications**
