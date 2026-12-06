
## Overview

This directory contains the Terraform configuration for the EKS cluster control plane. The actual cluster name, Kubernetes version, endpoint access settings, IAM role, subnet references, and logging options are defined in the Terraform files in this directory.

This component depends on the network foundation created by `../vpc`. Review the worker component after the control plane is ready.

## Files

| File | Purpose |
|---|---|
| `main.tf` | Declares the EKS cluster and associated resources. |
| `variable.tf` | Declares input variables. |
| `terraform.tfvars` | Supplies values for the declared variables. |
| `providers.tf` | Configures Terraform providers and AWS region. |
| `output.tf` | Exposes cluster attributes for later configuration. |

## Prerequisites

- Completed VPC/networking deployment, with the required subnet IDs available.
- AWS CLI v2 and Terraform CLI.
- AWS IAM permissions for the EKS resources declared in the configuration.
- AWS credentials configured for the intended account and region.

```bash
aws sts get-caller-identity
terraform version
```

## Configuration review

```bash
cd terraform/master
cat providers.tf
cat variable.tf
cat terraform.tfvars
cat output.tf
```

Confirm that:

- The cluster name and Kubernetes version are supported in the selected AWS region.
- The cluster uses the intended VPC and subnet IDs.
- Endpoint public/private access matches your security requirements.
- The cluster IAM role has the permissions required by EKS.
- Any cluster logging and encryption settings meet your requirements.
- The region matches the VPC and worker configuration.

Never expose cluster credentials or secrets in a public repository.

## Provision the EKS control plane

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Inspect the plan, particularly the cluster version, subnet associations, endpoint access, IAM role, and any replacement actions.

```bash
terraform apply
```

Display the configured outputs:

```bash
terraform output
```

Use the actual output names shown by Terraform. The worker configuration must refer to the same cluster and region.

## Configure kubectl access

After the cluster is created, configure the local kubeconfig. Replace the placeholders with the actual cluster name and region:

```bash
aws eks update-kubeconfig \
  --region <AWS_REGION> \
  --name <EKS_CLUSTER_NAME>
```

Verify the context and cluster:

```bash
kubectl config current-context
kubectl get nodes
kubectl get namespaces
```

It is normal for `kubectl get nodes` to show no nodes until the worker component has been deployed.

## Verification

Check the cluster from AWS:

```bash
aws eks describe-cluster \
  --region <AWS_REGION> \
  --name <EKS_CLUSTER_NAME> \
  --query 'cluster.{status:status,version:version,endpoint:endpoint}'
```

The cluster should report `ACTIVE` before proceeding with worker-node setup.

## Cleanup

Remove worker-node resources and other dependent resources before destroying the EKS control plane.

```bash
terraform plan -destroy
terraform destroy
```

Check whether add-ons, access entries, load balancers, or other dependent resources are managed by a separate state before destroying the cluster.

## Troubleshooting

| Issue | Checks |
|---|---|
| Cluster creation fails | Validate subnet IDs, IAM permissions, region support, and service quotas. |
| Cluster remains unavailable | Inspect EKS status and AWS events; allow provisioning time. |
| `kubectl` authentication fails | Refresh kubeconfig and verify the active AWS identity. |
| `kubectl` cannot reach the endpoint | Check endpoint access settings, network connectivity, and allowed client CIDRs. |
| No nodes appear | Deploy the worker component and verify node IAM/network configuration. |

## References

- [Amazon EKS documentation](https://docs.aws.amazon.com/eks/)
- [AWS CLI `update-kubeconfig`](https://docs.aws.amazon.com/cli/latest/reference/eks/update-kubeconfig.html)