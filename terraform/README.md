# Overview

This directory contains the Terraform configurations used to provision the AWS infrastructure for the MiniShop Kubernetes environment. The implementation is split into three components:

- `vpc/` — network foundation, such as the VPC and related networking resources defined by its Terraform files.
- `master/` — EKS control-plane configuration.
- `worker/` — worker-node configuration, IAM permissions, security groups, and EKS add-ons as defined by the files in that directory.

> **Important:** Terraform resources, variable names, resource names, and dependencies are determined by the `.tf` files. Review each component's `README.md`, `variables.tf`/`variable.tf`, `terraform.tfvars`, and outputs before applying changes.

## Repository layout

```text
terraform/
├── README.md
├── vpc/
├── master/
└── worker/
```

## Prerequisites

- An AWS account with permission to create and manage the resources declared in these Terraform configurations.
- An IAM identity for Terraform with appropriately scoped permissions. Avoid using root-account credentials.
- AWS CLI v2.
- Terraform CLI compatible with the version constraints in the configuration.
- Git.
- An SSH client if your selected resources or automation require SSH access.

Check the installed tools:

```bash
aws --version
terraform version
git --version
```

Install AWS CLI and Terraform using the official installation instructions for your Ubuntu release. Do not assume the newest Terraform version is compatible: check any `required_version` constraint in the `.tf` files first.

## AWS authentication

Configure credentials using an approved method, such as an AWS CLI profile or environment-based credentials.

```bash
aws configure
aws sts get-caller-identity
aws configure get region
```

The identity check should return the AWS account and caller ARN that you intend to use. The region must match the region configured in the Terraform provider and variable files. The project has previously used `ap-south-1`; verify the current configuration rather than relying on that value.

Do not commit access keys, session tokens, private keys, or credential files.

## Recommended deployment order

The expected infrastructure dependency order is:

1. VPC and networking.
2. EKS control plane.
3. Worker nodes, IAM permissions, security groups, and add-ons.

Read the README in each subdirectory before running Terraform. The exact dependency mechanism may be explicit Terraform references, remote state, data sources, or manually supplied outputs; follow the implementation in the files.

## Standard Terraform workflow

Run commands from the relevant component directory, not from this parent directory:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan carefully before approving an apply. Use `terraform plan -out=tfplan` and `terraform apply tfplan` when you want to apply the exact reviewed plan.

To inspect outputs:

```bash
terraform output
```

To inspect state resources:

```bash
terraform state list
```

Terraform state can contain sensitive values. Store it in a protected backend or otherwise restrict access. Do not publish state files or plan files.

## Updating infrastructure

After changing `.tf` files or input variables:

```bash
terraform fmt -recursive
terraform validate
terraform plan
```

Review replacements, deletions, networking changes, and IAM changes before applying. A Terraform plan is not automatically safe merely because it validates.

## Cleanup

Destroy resources in reverse dependency order:

1. Worker resources.
2. EKS control-plane resources.
3. VPC and networking resources.

From each component directory, inspect the destroy plan first:

```bash
terraform plan -destroy
terraform destroy
```

Do not destroy shared networking or state resources that are used by other workloads. Confirm that Kubernetes workloads, load balancers, volumes, and other dependent resources have been removed or intentionally retained before destroying their underlying infrastructure.

## Troubleshooting

| Symptom | Checks |
|---|---|
| AWS authentication failure | Run `aws sts get-caller-identity`; verify profile, environment variables, and credentials. |
| Wrong region | Compare provider configuration, variables, and AWS CLI region. |
| Access denied | Identify the denied AWS API action and grant only the required least-privilege permission. |
| Terraform initialization error | Check provider constraints, backend configuration, and network access. |
| Resource already exists | Check whether it is managed by another Terraform state or needs importing. |
| Unexpected replacement | Inspect the plan and resource lifecycle; do not apply until the replacement is understood. |
| State lock | Verify no other Terraform process is running before considering a lock recovery procedure. |

## Related documentation

- [`vpc/README.md`](vpc/README.md)
- [`master/README.md`](master/README.md)
- [`worker/README.md`](worker/README.md)

## Official references

- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [AWS CLI documentation](https://docs.aws.amazon.com/cli/)
- [Amazon EKS documentation](https://docs.aws.amazon.com/eks/)