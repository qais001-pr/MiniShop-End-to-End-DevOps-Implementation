
## Overview

This directory contains raw Kubernetes YAML manifests for deploying the MiniShop application and its supporting Kubernetes resources.

The repository layout includes:

```text
manifest/
├── admin/
├── ingress/
├── networkpolicies/
├── product_service/
├── user/
└── user_service/
```

The manifests represent the admin panel, user panel, product service, user service, ingress, and network policies. Inspect the YAML files to confirm namespaces, labels, image names/tags, ports, probes, resource requests/limits, and dependencies before applying.

## Prerequisites

- A running Kubernetes cluster and a working `kubectl` context.
- Worker nodes in `Ready` state.
- Container images published to a registry accessible by the cluster.
- Required application configuration and secrets.
- An ingress controller if you intend to use the included Ingress resource.
- Network-policy support in the cluster's CNI if you intend to enforce NetworkPolicies.
- Any external dependencies required by the application, such as the configured database.

Verify cluster access:

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl get namespaces
```

## Security and configuration

Before applying manifests, inspect:

```bash
grep -RniE 'image:|namespace:|containerPort:|targetPort:|secretKeyRef:|configMapKeyRef:' .
```

Check the following:

- Image registry, repository, and tag are correct.
- Container ports match Service target ports.
- ConfigMap keys match the application environment-variable names.
- Secret keys match the references in Deployments.
- Database connectivity and external allowlists are configured.
- Resource requests and limits are suitable for the cluster.
- Ingress hostnames and paths match your environment.

**Secrets warning:** `product_service/secret.yaml` and `user_service/secret.yaml` are present in this repository. Never commit real credentials. Use placeholders in tracked examples and provide real values through a secure secret-management process. If real credentials have already been committed, rotate them; deleting a file in a later commit does not remove it from Git history.

## Deployment order

Apply supporting configuration and policies before application workloads, while ensuring that policy rules do not block required traffic.

First inspect the manifests:

```bash
find . -name '*.yaml' -o -name '*.yml'
```

Validate YAML locally if a YAML linter is installed. Then review rendered Kubernetes objects:

```bash
kubectl apply --dry-run=client -f networkpolicies/
kubectl apply --dry-run=client -f product_service/
kubectl apply --dry-run=client -f user_service/
```

The dry-run commands validate each directory independently; they do not prove that cross-resource dependencies or live network connectivity are correct.

Apply the resources in a dependency-aware order. A typical sequence is:

```bash
kubectl apply -f networkpolicies/
kubectl apply -f product_service/
kubectl apply -f user_service/
kubectl apply -f user/
kubectl apply -f admin/
kubectl apply -f ingress/
```

Adjust this order if the manifests require a namespace, Secret, ConfigMap, or other resource to exist first. If the YAML specifies namespaces, ensure those namespaces exist before applying. If it does not, Kubernetes uses the current namespace.

## Verification

```bash
kubectl get deployments,pods,services -A
kubectl get networkpolicies -A
kubectl get ingress -A
kubectl get events -A --sort-by=.metadata.creationTimestamp
```

Inspect a failing workload:

```bash
kubectl describe pod <POD_NAME> -n <NAMESPACE>
kubectl logs <POD_NAME> -n <NAMESPACE>
kubectl get endpoints -n <NAMESPACE>
```

Replace placeholders with actual values. For multi-container pods, specify `-c <CONTAINER_NAME>` when needed.

## Updating an application

Update the image in the relevant Deployment manifest, validate the change, and apply it:

```bash
kubectl diff -f <MANIFEST_FILE>
kubectl apply -f <MANIFEST_FILE>
kubectl rollout status deployment/<DEPLOYMENT_NAME> -n <NAMESPACE>
```

Rollback if the Deployment supports rollout history:

```bash
kubectl rollout undo deployment/<DEPLOYMENT_NAME> -n <NAMESPACE>
```

## Cleanup

Delete only the resources managed by this application:

```bash
kubectl delete -f ingress/
kubectl delete -f admin/
kubectl delete -f user/
kubectl delete -f user_service/
kubectl delete -f product_service/
kubectl delete -f networkpolicies/
```

Review namespaces, shared resources, and external dependencies before deletion. Do not delete shared cluster resources unintentionally.

## Troubleshooting

| Symptom | Checks |
|---|---|
| `ImagePullBackOff` | Image name/tag, registry access, and image-pull secret. |
| `CrashLoopBackOff` | Container logs, environment variables, startup command, and probes. |
| Service has no endpoints | Pod labels, Service selector, readiness, and namespace. |
| Ingress does not route | Ingress controller, class, host/path rules, and Service backend. |
| Database timeout | DNS, egress policy, database allowlist, credentials, and TLS settings. |
| NetworkPolicy blocks traffic | Pod selectors, namespace selectors, ingress/egress rules, and CNI enforcement. |
| Pod remains Pending | Node capacity, resource requests, taints, affinity, and PVC status. |

## References

- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Kubernetes Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Kubernetes NetworkPolicies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Kubernetes Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/)