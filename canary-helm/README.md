
## Overview

This chart provides a Canary deployment configuration for MiniShop using Helm and Istio traffic management.

A Canary deployment runs a candidate version alongside a stable version and gradually directs a controlled portion of traffic to the candidate. Istio `VirtualService` routing and `DestinationRule` subsets can implement this pattern when their selectors, labels, hostnames, and ports are consistent.

The actual traffic weights, subset labels, service names, and image values are defined in this chart. Inspect them before deployment; do not assume a default traffic percentage.

## Chart structure

```text
canary-helm/
├── Chart.yaml
├── values.yaml
├── values.example.yaml
└── templates/
    ├── admin/
    ├── canary/
    ├── ingress/
    ├── networkpolicies/
    ├── product_service/
    ├── user/
    └── userservice/
```

The `templates/canary/` directory contains the Istio `DestinationRule` and `VirtualService` templates. The product-service templates include stable and canary workloads.

## Prerequisites

- Kubernetes cluster with sufficient capacity to run stable and candidate pods simultaneously.
- Helm 3 or compatible version.
- `kubectl` configured for the target cluster.
- Istio installed and healthy, including the required control plane and data plane proxies.
- Sidecar injection enabled for the relevant namespace, or another supported Istio data-plane configuration.
- Application images, configuration, and Secrets available.
- Required ingress and NetworkPolicy components configured.

Verify the cluster:

```bash
kubectl get nodes
helm version
kubectl get pods -n istio-system
istioctl version
```

If `istioctl` is not installed, use the installation method and version matching your Istio control plane.

## Review chart configuration

```bash
cd canary-helm
cat Chart.yaml
cat values.yaml
cat values.example.yaml
```

Inspect the templates:

```bash
find templates -type f -maxdepth 4
cat templates/canary/destinationrule.yaml
cat templates/canary/virtualservice.yaml
```

Confirm:

- Stable and canary Deployments have the intended labels.
- `DestinationRule` subsets select those exact labels.
- `VirtualService` destination host and subset names match the DestinationRule and Kubernetes Service.
- Route weights add up to 100 for each weighted route.
- Service ports and protocol settings are correct.
- Istio sidecars are injected where required.
- Ingress and NetworkPolicy rules permit the intended traffic.

## Validate and render

```bash
helm lint .
helm template minishop . --namespace minishop
```

For environment-specific values:

```bash
helm template minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

Review the rendered Deployment, Service, DestinationRule, VirtualService, and NetworkPolicy resources.

## Install or upgrade

```bash
kubectl create namespace minishop --dry-run=client -o yaml | kubectl apply -f -
```

Ensure Istio injection is configured for the namespace before creating workloads. The exact injection command depends on the installed Istio version and namespace configuration; verify it with your Istio installation.

Install:

```bash
helm upgrade --install minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

If no separate environment file is used, omit the `-f` argument and use the chart's reviewed values.

## Verify Canary resources

```bash
helm status minishop -n minishop
kubectl get deployments,pods,services -n minishop
kubectl get destinationrules,virtualservices -n minishop
```

Check Istio configuration:

```bash
istioctl analyze -n minishop
```

Inspect the actual traffic configuration:

```bash
kubectl get virtualservice -n minishop -o yaml
kubectl get destinationrule -n minishop -o yaml
```

Confirm that stable and canary subsets have healthy endpoints and that the intended traffic weights are applied. Use application metrics, logs, and controlled requests to assess the candidate version before increasing traffic.

## Progression and rollback

Increase the Canary weight in the Helm values or template configuration in controlled stages, render the chart, review the diff, and upgrade the release. Do not change weights blindly; use error rate, latency, saturation, and application health as promotion criteria.

```bash
helm diff upgrade minishop . -n minishop
helm upgrade minishop . -n minishop -f <ENVIRONMENT_VALUES_FILE>
```

The `helm diff` command requires the Helm Diff plugin. If it is not installed, use `helm template` and inspect the output before upgrading.

For rollback:

```bash
helm history minishop -n minishop
helm rollback minishop <REVISION> -n minishop
```

Also verify that the restored VirtualService weights and DestinationRule subsets match the intended stable version.

## Cleanup

```bash
helm uninstall minishop -n minishop
```

Do not remove the shared Istio installation if other applications use it. Check for remaining Istio and Kubernetes resources before deleting the namespace.

## Troubleshooting

- **No Canary traffic:** check VirtualService host, route, weights, DestinationRule subset names, and Service endpoints.
- **Subset has no endpoints:** verify Deployment labels match DestinationRule subset selectors.
- **Istio resources rejected:** inspect CRD availability and run `istioctl analyze`.
- **No sidecar proxy:** check namespace injection configuration and pod creation time; existing pods may need recreation.
- **503 responses:** inspect proxy configuration, endpoints, readiness, mTLS policy, and service ports.
- **NetworkPolicy blocks requests:** validate ingress/egress policy rules and CNI enforcement.

## References

- [Istio traffic management](https://istio.io/latest/docs/concepts/traffic-management/)
- [Istio VirtualService](https://istio.io/latest/docs/reference/config/networking/virtual-service/)
- [Istio DestinationRule](https://istio.io/latest/docs/reference/config/networking/destination-rule/)
- [Helm documentation](https://helm.sh/docs/)