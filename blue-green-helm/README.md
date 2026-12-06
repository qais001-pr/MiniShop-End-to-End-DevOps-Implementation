
## Overview

This Helm chart implements a Blue-Green deployment pattern for MiniShop using separate product-service versions and Istio traffic management.

Blue-Green deployment maintains two application environments:

- **Blue:** the currently active version.
- **Green:** the candidate version.

The traffic-routing configuration determines which version receives production traffic. In this chart, the `blue-green` templates include a `DestinationRule`, a preview product-service resource, and a `VirtualService`. Inspect the actual selectors, hosts, subsets, and weights to establish precisely how the chart switches traffic.

## Chart structure

```text
blue-green-helm/
├── Chart.yaml
├── values.yaml
├── values.example.yaml
└── templates/
    ├── admin/
    ├── blue-green/
    ├── ingress/
    ├── networkpolicies/
    ├── product_service/
    ├── user/
    └── userservice/
```

The product-service templates include blue and green Deployments, a Service, configuration, and Secret templates.

## Prerequisites

- Kubernetes cluster with enough capacity to run both versions concurrently.
- Helm 3 or compatible version.
- `kubectl` configured for the intended cluster.
- Istio control plane and required data-plane proxies installed and healthy.
- Required Istio CRDs available.
- Application images and configuration for both versions.
- Securely provisioned application Secrets.
- Ingress controller and NetworkPolicy support if required by the chart.

Check the environment:

```bash
kubectl get nodes
helm version
kubectl get pods -n istio-system
kubectl get crd | grep -E 'virtualservices|destinationrules'
```

## Review values and templates

```bash
cd blue-green-helm
cat Chart.yaml
cat values.yaml
cat values.example.yaml
```

Inspect the routing and product-service resources:

```bash
cat templates/blue-green/destinationrule.yaml
cat templates/blue-green/virtualservice.yaml
cat templates/blue-green/product-service-preview.yaml
cat templates/product_service/blue-deployment.yaml
cat templates/product_service/green-deployment.yaml
cat templates/product_service/service.yaml
```

Confirm:

- Blue and Green Deployments use distinct, correct labels.
- DestinationRule subsets select the intended version labels.
- VirtualService hosts and subset names match the Service and DestinationRule.
- The active traffic route points to the intended version.
- Preview routing, if configured, is restricted to the intended testing path or audience.
- Service ports, readiness probes, and resource settings are correct.
- Both versions have compatible configuration and access to required dependencies.

## Validate and render

```bash
helm lint .
helm template minishop . --namespace minishop
```

Render with environment-specific values if applicable:

```bash
helm template minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

Review the rendered resources and ensure the routing rules refer to resources that will actually be created.

## Install or upgrade

Create the namespace if needed:

```bash
kubectl create namespace minishop --dry-run=client -o yaml | kubectl apply -f -
```

Ensure Istio injection is configured as required by the cluster. Then install:

```bash
helm upgrade --install minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

If you are using the chart's default `values.yaml`, omit the `-f` argument.

## Verify Blue-Green resources

```bash
helm status minishop -n minishop
kubectl get deployments,pods,services -n minishop
kubectl get virtualservices,destinationrules -n minishop
```

Inspect the actual routing rules:

```bash
kubectl get virtualservice -n minishop -o yaml
kubectl get destinationrule -n minishop -o yaml
```

Verify that both versions are healthy before switching production traffic. Test the candidate version through the preview route if one is configured. Confirm application behavior, logs, latency, error rate, and dependency connectivity.

## Switching traffic

The switch mechanism is defined by the chart's VirtualService configuration and values. Update the active destination or weights according to the actual template design, render the chart, inspect the diff, and then upgrade.

```bash
helm template minishop . -n minishop -f <ENVIRONMENT_VALUES_FILE>
helm upgrade minishop . \
  --namespace minishop \
  -f <ENVIRONMENT_VALUES_FILE>
```

After switching, verify that production traffic reaches the intended version. Keep the previous version available until the new version has passed validation and the rollback window has ended.

Do not delete the previous Deployment immediately after a successful switch.

## Rollback

If the new version fails validation, change routing back to the previously healthy version using the chart's configured routing values and apply the Helm upgrade. You can also restore a previous Helm release revision:

```bash
helm history minishop -n minishop
helm rollback minishop <REVISION> -n minishop
```

Verify the VirtualService, DestinationRule, and endpoint state after rollback.

## Cleanup

```bash
helm uninstall minishop -n minishop
```

This removes resources managed by the Helm release. It does not necessarily remove persistent data or external dependencies. Do not uninstall shared Istio components used by other applications.

## Troubleshooting

- **Traffic reaches the wrong version:** inspect VirtualService destinations, weights, hosts, and the active Service.
- **Blue or Green subset has no endpoints:** check Deployment labels and DestinationRule selectors.
- **Preview route fails:** verify the preview VirtualService route, gateway/host configuration, and backend Service.
- **Istio configuration errors:** check CRDs and run `istioctl analyze -n minishop`.
- **Candidate pods are unhealthy:** inspect logs, probes, configuration, resource limits, and database connectivity.
- **Rollback does not restore expected traffic:** inspect Helm revision values and the live VirtualService/DestinationRule objects.

## References

- [Istio traffic management](https://istio.io/latest/docs/concepts/traffic-management/)
- [Istio VirtualService](https://istio.io/latest/docs/reference/config/networking/virtual-service/)
- [Istio DestinationRule](https://istio.io/latest/docs/reference/config/networking/destination-rule/)
- [Helm documentation](https://helm.sh/docs/)