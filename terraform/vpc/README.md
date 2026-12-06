
## Overview

This directory contains the Terraform configuration for the AWS network foundation used by the MiniShop EKS environment.

The exact resources and CIDR ranges are defined in `main.tf`, `variable.tf`, `terraform.tfvars`, and `output.tf`. Review those files before provisioning. Do not assume subnet counts, availability zones, NAT gateway design, or CIDR values from this guide.

## Files

| File | Purpose |
|---|---|
| `main.tf` | Declares the VPC and networking resources. |
| `variable.tf` | Declares configurable input variables. |
| `terraform.tfvars` | Supplies values for declared variables. |
| `output.tf` | Exposes selected resource attributes for later stages. |
| `provider.tf` | Configures Terraform providers and AWS region. |

## Prerequisites

- AWS account and an IAM identity permitted to create the declared VPC resources.
- AWS CLI v2 and Terraform CLI.
- AWS credentials configured locally.
- A confirmed AWS region and non-overlapping CIDR plan.

Verify authentication:

```bash
aws sts get-caller-identity
aws configure get region
terraform version
```

## Review configuration

From this directory:

```bash
cd terraform/vpc
```

Inspect the configuration and outputs:

```bash
cat provider.tf
cat variable.tf
cat terraform.tfvars
cat output.tf
```

Before applying, confirm:

- AWS region and availability zones.
- VPC and subnet CIDR ranges do not overlap with connected networks.
- Public/private subnet placement matches the intended design.
- Internet and NAT routing meets the cluster's requirements.
- Any tags or Kubernetes subnet-discovery tags are correct for the EKS configuration.
- The Terraform state/backend is configured appropriately.

Do not put AWS credentials in `terraform.tfvars`.

## Provision the VPC

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the proposed VPC, subnet, route-table, gateway, and security-related changes. If the plan is correct:

```bash
terraform apply
```

Record the outputs:

```bash
terraform output
```

Use the actual output names and values when configuring the EKS control-plane and worker components. Do not manually guess subnet IDs.

## Verify in AWS

Use Terraform outputs and the AWS console or CLI to verify the resources. Example discovery commands:

```bash
aws ec2 describe-vpcs --filters "Name=tag:Name,Values=*"
aws ec2 describe-subnets --filters "Name=vpc-id,Values=<VPC_ID>"
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=<VPC_ID>"
```

Replace `<VPC_ID>` with the actual VPC ID. The tag filter is only an example; adjust it to match the tags in the configuration.

## Cleanup

Only destroy this VPC after dependent EKS resources and other resources attached to it have been removed.

```bash
terraform plan -destroy
terraform destroy
```

Review the destroy plan carefully. VPC deletion can fail while network interfaces, load balancers, NAT gateways, or other dependent resources remain.

## Troubleshooting

- **CIDR overlap:** choose non-overlapping address ranges and update dependent configuration consistently.
- **Insufficient permissions:** inspect the denied AWS action and adjust the IAM policy narrowly.
- **Availability Zone errors:** verify that the selected AZs are available in the configured region.
- **VPC deletion blocked:** identify and remove dependent resources before retrying.
- **EKS cannot discover subnets:** check subnet tags, route tables, and the subnet IDs passed to the EKS configuration.

## References

- [Amazon VPC documentation](https://docs.aws.amazon.com/vpc/)
- [Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)