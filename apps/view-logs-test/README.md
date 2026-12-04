# Application Logs tab test (`view-logs-app`)

Exercises the GitOps console **Logs** tab (runtime container stdout/stderr — same as Pod → Logs).

This is **not** Argo sync / History / Sources / YAML. Those tabs have different data.

## What it tests

| Workload | Discovery path | Why it matters |
|----------|----------------|----------------|
| **Deployment** `api-worker` (3 replicas) | Deployment → ReplicaSet → Pod | Multi-pod dropdown; ownerRef walk |
| Containers `api` + `worker` + init `init-setup` | Pod `.spec.containers` / initContainers | Container dropdown is **not** hardcoded (not nginx/memcached) |
| **StatefulSet** `cache` (2 replicas) | StatefulSet → Pod | STS ownerRef |
| **Job** `oneshot-batch` | Job → Pod | Job ownerRef |
| **CronJob** `heartbeat` | CronJob → Job → Pod | CronJob → Job walk |
| **DaemonSet** `node-agent` | DaemonSet → Pod | DS ownerRef |
| **Pod** `standalone-logger` | Pod in `status.resources` | Bare Pod match |

Each container prints a distinct prefix (`[api]`, `[worker]`, `[redis]`, …) so you can confirm the Log Viewer is showing that process’s stdout.

## Apply

```bash
# 1) Push manifests to GitHub main first
git add apps/view-logs-test
git commit -m "Add view-logs-app for Application Logs tab testing"
git push origin main

# 2) Apply Application
chmod +x apps/view-logs-test/apply.sh
./apps/view-logs-test/apply.sh
```

Or:

```bash
kubectl apply -f apps/view-logs-test/application.yaml
```

Do **not** recursively apply `manifests/` — Argo CD syncs those from Git.

## UI checklist

1. Project: **`openshift-gitops`**
2. **Applications → view-logs-app → Logs**
3. **Pod** dropdown: several Running pods (api-worker-*, cache-0/1, node-agent-*, standalone-logger, plus Job/CronJob pods when present)
4. **Container** dropdown: changes per pod (`api`/`worker`/`init-setup` on Deployment pods; `redis` on STS; `agent` on DS; etc.)
5. Log lines match the selected container prefix
6. History / Sources / YAML still hold sync / Git / YAML — not this tab

## Cleanup

```bash
kubectl delete -f apps/view-logs-test/application.yaml
kubectl delete namespace view-logs-test --ignore-not-found
```
