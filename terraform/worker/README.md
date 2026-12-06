
## Overview

This directory contains the Terraform configuration for the EKS worker layer. Its files include worker infrastructure, data lookups, IAM policies/roles, security groups, outputs, and EKS add-ons.

The exact worker model (managed node group, self-managed nodes, or another configuration), instance types, scaling values, and add-ons must be confirmed from the Terraform source before deployment.

## Files

| File | Purpose |
|---|---|
| `main.tf` | Declares worker-node resources. |
| `addons.tf` | Declares EKS add-ons. |
| `data.tf` | Looks up existing AWS or Terraform-managed information. |
| `rolepolicy.tf` | Declares IAM roles and policy attachments. |
| `securitygroups.tf` | Declares security groups and rules. |
| `variables.tf` | Declares input variables. |
| `terraform.tfvars` | Supplies variable values. |
| `provider.tf` | Configures providers and region. |
| `output.tf` | Exposes selected resource attributes. |

## Prerequisites

- VPC and EKS control plane already provisioned.
- Cluster name, region, and required subnet/network information available.
- AWS CLI v2, Terraform CLI, and `kubectl`.
- AWS IAM permissions for the worker resources and add-ons.
- A working kubeconfig for the target cluster.

```bash
aws sts get-caller-identity
terraform version
kubectl config current-context
kubectl get nodes
```

## Review configuration

```bash
cd terraform/worker
cat variables.tf
cat terraform.tfvars
cat addons.tf
cat rolepolicy.tf
cat securitygroups.tf
```

Confirm:

- The cluster name and region match the EKS control plane.
- Worker subnets belong to the intended VPC.
- Node instance types and AMI/Kubernetes compatibility are valid.
- Desired, minimum, and maximum capacity values are sensible.
- IAM permissions follow least privilege.
- Security-group rules permit required cluster and workload communication.
- Add-on versions are compatible with the cluster Kubernetes version.
- The configured add-ons match the cluster's networking and storage requirements.

## Provision worker resources

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review all IAM, security-group, node, scaling, and add-on changes. Then apply:

```bash
terraform apply
```

## Verify worker nodes and add-ons

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get daemonsets -A
```

Inspect EKS add-ons through AWS CLI:

```bash
aws eks list-addons \
  --cluster-name <EKS_CLUSTER_NAME> \
  --region <AWS_REGION>
```

For a particular add-on:

```bash
aws eks describe-addon \
  --cluster-name <EKS_CLUSTER_NAME> \
  --addon-name <ADDON_NAME> \
  --region <AWS_REGION>
```

Replace placeholders with the actual values.

## Cleanup

Remove application workloads and dependent Kubernetes resources first. Then destroy worker resources before destroying the EKS control plane.

```bash
terraform plan -destroy
terraform destroy
```

If the worker configuration creates an Auto Scaling group or managed node group, verify that it has been removed. Do not manually delete resources still managed by Terraform unless you have planned the state reconciliation.

## Troubleshooting

- **Nodes do not join:** check node IAM role, subnet routes, security groups, cluster endpoint reachability, and node bootstrap/user data.
- **Node group creation fails:** check instance-type availability, service quotas, subnet capacity, and IAM permissions.
- **Add-on is unhealthy:** inspect add-on status, compatibility, pod events, and IAM permissions.
- **Pods remain pending:** inspect node capacity, taints, resource requests, and scheduling events.
- **Networking problems:** check the VPC CNI configuration, security groups, routes, and Kubernetes network policies.

## References

- [EKS managed node groups](https://docs.aws.amazon.com/eks/latest/userguide/managed-node-groups.html)
- [EKS add-ons](https://docs.aws.amazon.com/eks/latest/userguide/eks-add-ons.html)
- [Kubernetes troubleshooting](https://kubernetes.io/docs/tasks/debug/)