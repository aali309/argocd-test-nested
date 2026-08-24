# Multi-source Application (different revisions) — console UI test

Creates Application **`multi-source-app`** in **`openshift-gitops`** with three Git sources, each on a **different `targetRevision`**, so you can exercise the **Sources** tab (Type / Repository / Target Revision / Path).

| Source path | Target revision | Ref | Notes |
|-------------|-----------------|-----|--------|
| `apps/multi-source-test/source-main` | `main` | `main-workloads` | OpenShift-safe ConfigMap + Deployment → `multi-source-test` |
| `apps/app1` | `my-annotated-tag` | `tag-app1` | Directory exclude skips invalid `argo-config.json` + `values/**` |
| `apps/app4` | `multiSource` | `branch-app4` | Manifests target namespace **`app4`** (created by `namespace.yaml`) |

Destination: **`multi-source-test`** (plus **`app4`** for the third source).

## Apply

```bash
# 1) Push this folder to GitHub main first (needed for source-main)
git add apps/multi-source-test
git commit -m "Add multi-source Application test with different revisions"
git push origin main

# 2) Apply Application + namespace
chmod +x apps/multi-source-test/apply.sh
./apps/multi-source-test/apply.sh
```

Or:

```bash
kubectl apply -f apps/multi-source-test/namespace.yaml
kubectl apply -f apps/multi-source-test/application.yaml
```

Do **not** recursively apply `source-main/` — Argo CD syncs that from Git.

## UI

1. Project: **`openshift-gitops`**
2. **GitOps → Applications → multi-source-app**
3. Open the **Sources** tab

You should see three rows with Target Revisions **`main`**, **`my-annotated-tag`**, and **`multiSource`**.

## Cleanup

```bash
kubectl delete -f apps/multi-source-test/application.yaml
kubectl delete -f apps/multi-source-test/namespace.yaml
```
