
## Overview

This Helm chart deploys the MiniShop application using Kubernetes Deployments and the rolling-update strategy.

A rolling update gradually replaces old application pods with new pods according to the Deployment's `strategy.rollingUpdate` settings. The actual strategy, probes, resource settings, image tags, and service configuration are defined in this chart's templates and values.

## Chart structure

```text
rolling-helm/
├── Chart.yaml
├── values.yaml
├── values.example.yaml
└── templates/
    ├── admin/
    ├── ingress/
    ├── networkpolicies/
    ├── product_service/
    ├── user/
    └── userservice/
```

## Prerequisites

- Kubernetes cluster with worker nodes in `Ready` state.
- `kubectl` configured for the intended cluster.
- Helm 3 or a compatible Helm version.
- Application container images available from the configured registry.
- Required ConfigMaps and Secrets supplied securely.
- An ingress controller if the chart's Ingress resource is enabled.
- NetworkPolicy-capable CNI if network policies are enabled.

```bash
kubectl get nodes
helm version
kubectl config current-context
```

## Review values and templates

```bash
cd rolling-helm
cat Chart.yaml
cat values.yaml
cat values.example.yaml
```

Update the values for the target environment. Check image repositories and tags, namespaces, service ports, ingress settings, resource requests/limits, HPA settings, and application configuration.

Do not store production passwords, database URIs, API tokens, or signing keys in a public `values.yaml`. Use a secure secret-management workflow. If the chart expects Kubernetes Secret objects, ensure the required Secret data exists before rollout.

## Validate and render the chart

```bash
helm lint .
helm template minishop . --namespace minishop
```

If using a separate values file:

```bash
helm template minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

Review the rendered manifests before deployment. Confirm that the rendered resources reference the intended images, namespaces, selectors, and Secrets.

## Install or upgrade

Create the namespace if it does not already exist:

```bash
kubectl create namespace minishop --dry-run=client -o yaml | kubectl apply -f -
```

Install:

```bash
helm install minishop . --namespace minishop
```

Upgrade an existing release:

```bash
helm upgrade minishop . --namespace minishop
```

With an environment values file:

```bash
helm upgrade --install minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

Use the same values file consistently for upgrades. Avoid using `--reuse-values` without understanding which previous settings will be retained.

## Rolling update verification

Check release and resources:

```bash
helm status minishop -n minishop
kubectl get deployments,pods,services -n minishop
```

Watch a Deployment rollout:

```bash
kubectl rollout status deployment/<DEPLOYMENT_NAME> -n minishop
kubectl rollout history deployment/<DEPLOYMENT_NAME> -n minishop
```

Inspect the Deployment strategy:

```bash
kubectl get deployment <DEPLOYMENT_NAME> -n minishop \
  -o jsonpath='{.spec.strategy}'
```

A successful rollout should complete without unavailable replicas beyond the configured rollout behavior. Check application health and service traffic as well; a completed rollout alone does not prove application correctness.

## Rollback

Review revision history:

```bash
helm history minishop -n minishop
```

Rollback to a known-good Helm revision:

```bash
helm rollback minishop <REVISION> -n minishop
```

Alternatively, use Kubernetes Deployment rollback only when it is appropriate for the Helm-managed resource. Prefer Helm rollback so the release state remains consistent.

## Cleanup

```bash
helm uninstall minishop -n minishop
```

This removes resources managed by the Helm release, but persistent volumes, external cloud resources, or separately managed resources may remain. Review them before deleting the namespace.

## Troubleshooting

- **Helm template error:** inspect values, required fields, and template expressions.
- **Pods cannot pull images:** verify registry path, tag, and image-pull credentials.
- **Rollout stalls:** inspect Deployment conditions, pod events, readiness probes, and available node capacity.
- **Service outage during rollout:** review readiness probes, replica count, and `maxUnavailable`/`maxSurge`.
- **HPA has no metrics:** verify Metrics Server and resource requests.
- **Ingress fails:** check ingress controller status, IngressClass, host/path, and backend Service.

## References

- [Helm documentation](https://helm.sh/docs/)
- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)