# MiniShop – End-to-End DevOps Implementation

An end-to-end DevOps implementation of a microservices-based e-commerce application using AWS, Terraform, Ansible, Kubernetes, Helm, and Istio.

This project demonstrates cloud infrastructure provisioning, Kubernetes cluster configuration, application deployment, network security, and multiple deployment strategies.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Infrastructure Provisioning](#infrastructure-provisioning)
- [EKS Configuration](#eks-configuration)
- [Ansible Automation](#ansible-automation)
- [Application Deployment](#application-deployment)
- [Deployment Strategies](#deployment-strategies)
- [Network Security](#network-security)
- [Verification and Monitoring](#verification-and-monitoring)
- [Troubleshooting](#troubleshooting)
- [Cleanup](#cleanup)
- [Documentation](#documentation)

---

## Project Overview

MiniShop is a microservices-based e-commerce application deployed on Amazon Elastic Kubernetes Service (EKS).

The primary objective of this project is to implement an automated and scalable DevOps environment using Infrastructure as Code (IaC), configuration management, container orchestration, and service mesh technologies.

The project covers three different Kubernetes deployment strategies:

1. Rolling Update
2. Canary Deployment
3. Blue-Green Deployment

Each deployment strategy has a separate Helm chart to maintain independent configurations and deployment workflows.

### Key Objectives

- Provision AWS infrastructure using Terraform.
- Configure Amazon EKS and worker nodes.
- Automate cluster configuration using Ansible.
- Deploy microservices using Kubernetes manifests.
- Package application resources using Helm.
- Implement Rolling, Canary, and Blue-Green deployments.
- Manage application traffic using Istio.
- Apply Kubernetes NetworkPolicies for network security.

---

## Architecture

The implementation follows this general workflow:

```text
                  Developer
                      |
                      |
                 Git Repository
                      |
          +-----------+-----------+
          |                       |
       Terraform               Ansible
          |                       |
          |                  EKS Configuration
          |                  Helm Installation
          |                  Ingress Setup
          |
       AWS Infrastructure
          |
          +-----------------------+
          |                       |
         VPC                 Amazon EKS
                                  |
                         Worker Nodes
                                  |
                       Kubernetes Cluster
                                  |
                    +-------------+-------------+
                    |             |             |
                  Admin         User          Backend
                  Panel         Panel        Microservices
                                                |
                                      +---------+---------+
                                      |                   |
                                 User Service       Product Service
                                      |                   |
                                      +---------+---------+
                                                |
                                          MongoDB Atlas
```

### Deployment Architecture

The project provides three independent deployment approaches:

```text
                 MiniShop Application
                          |
              +-----------+-----------+
              |           |           |
           Rolling      Canary     Blue-Green
              |           |           |
            Helm        Helm        Helm
              |           |           |
         Kubernetes     Istio       Istio
         Deployment   Traffic       Traffic
                      Management   Switching
```

---

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud Provider | AWS |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| Containerization | Docker |
| Container Orchestration | Kubernetes |
| Managed Kubernetes | Amazon EKS |
| Package Management | Helm |
| Service Mesh | Istio |
| Traffic Management | VirtualService, DestinationRule |
| Ingress | NGINX Ingress Controller |
| Network Security | Kubernetes NetworkPolicies |
| Application Backend | Node.js, Express.js |
| Database | MongoDB Atlas |
| Version Control | Git, GitHub |

---

## Repository Structure

```text
MiniShop-End-to-End-DevOps-Implementation/
│
├── README.md
│
├── terraform/
│   ├── README.md
│   ├── vpc/
│   ├── master/
│   └── worker/
│
├── ansible/
│   ├── README.md
│   ├── ansible.cfg
│   ├── inventory/
│   ├── playbooks/
│   └── requirements.txt
│
├── manifest/
│   ├── README.md
│   ├── admin/
│   ├── ingress/
│   ├── networkpolicies/
│   ├── product_service/
│   ├── user/
│   └── user_service/
│
├── rolling-helm/
│   ├── README.md
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│
├── canary-helm/
│   ├── README.md
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│
└── blue-green-helm/
    ├── README.md
    ├── Chart.yaml
    ├── values.yaml
    └── templates/
```

---

## Prerequisites

Before starting the implementation, ensure that the following tools and services are available.

### Cloud Requirements

- AWS Account.
- IAM user or role with appropriate permissions.
- AWS CLI v2.
- Access to the intended AWS region.

### Local Development Environment

Recommended operating system: Ubuntu 22.04 or newer.

Required tools:

| Tool | Purpose |
|---|---|
| Git | Source code management |
| AWS CLI | AWS resource management |
| Terraform | Infrastructure provisioning |
| Python 3 | Ansible runtime |
| Ansible | Infrastructure configuration |
| Docker | Container management |
| kubectl | Kubernetes management |
| Helm | Kubernetes application packaging |
| Istio CLI | Service mesh management |

### Verify Installation

```bash
git --version
aws --version
terraform version
python3 --version
ansible --version
docker --version
kubectl version --client
helm version
```

Install compatible versions of these tools according to the project configuration and official documentation.

---

## Infrastructure Provisioning

Terraform is used to provision the AWS infrastructure.

The Terraform implementation is divided into three components.

### 1. VPC Provisioning

Directory:

```text
terraform/vpc/
```

Responsibilities:

- Create the AWS VPC.
- Configure networking resources.
- Configure subnets and routing as defined in the Terraform configuration.
- Expose outputs required by subsequent infrastructure components.

Navigate to the directory:

```bash
cd terraform/vpc
```

Execute:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

### 2. EKS Control Plane Provisioning

Directory:

```text
terraform/master/
```

Responsibilities:

- Create the Amazon EKS cluster.
- Configure the Kubernetes control plane.
- Associate the cluster with the provisioned network.
- Configure cluster access and related resources.

Execute:

```bash
cd terraform/master

terraform init
terraform validate
terraform plan
terraform apply
```

### 3. Worker Node Provisioning

Directory:

```text
terraform/worker/
```

Responsibilities:

- Configure EKS worker nodes.
- Configure IAM roles and policies.
- Configure security groups.
- Install and manage configured EKS add-ons.

Execute:

```bash
cd terraform/worker

terraform init
terraform validate
terraform plan
terraform apply
```

> **Note:** Review each Terraform component's README for configuration requirements, variable values, dependencies, and outputs.

---

## EKS Configuration

After successfully provisioning the EKS cluster, configure local Kubernetes access.

```bash
aws eks update-kubeconfig \
  --region <AWS_REGION> \
  --name <EKS_CLUSTER_NAME>
```

Verify cluster connectivity:

```bash
kubectl get nodes -o wide
kubectl get namespaces
kubectl get pods -A
```

The worker nodes should reach the `Ready` state before deploying application workloads.

---

## Ansible Automation

Ansible automates post-provisioning configuration.

Directory:

```text
ansible/
```

Available playbooks:

| Playbook | Responsibility |
|---|---|
| configure-eks.yaml | EKS configuration |
| install-helm.yaml | Helm installation |
| install-ingress.yaml | Ingress configuration |
| site.yaml | Main automation entry point |

### Setup Python Environment

```bash
cd ansible

sudo apt update
sudo apt install -y python3 python3-pip python3-venv

python3 -m venv .venv
source .venv/bin/activate

pip install --upgrade pip
pip install -r requirements.txt
```

Install Ansible if it is not already included in the dependencies:

```bash
pip install ansible
```

### Execute Playbooks

Inspect the playbook tasks first:

```bash
ansible-playbook -i inventory/hosts.ini \
  playbooks/site.yaml --list-tasks
```

Execute:

```bash
ansible-playbook -i inventory/hosts.ini \
  playbooks/site.yaml
```

The execution order and prerequisites should follow the actual tasks defined in `site.yaml`.

---

## Application Deployment

The project supports two Kubernetes deployment approaches:

1. Kubernetes raw manifests.
2. Helm-based deployments.

### Kubernetes Manifests

Directory:

```text
manifest/
```

Contains Kubernetes resources for:

- Admin Panel.
- User Panel.
- Product Service.
- User Service.
- Ingress.
- NetworkPolicies.

Apply the resources after configuring their required namespaces, images, ConfigMaps, and Secrets.

Example:

```bash
kubectl apply -f manifest/networkpolicies/
kubectl apply -f manifest/product_service/
kubectl apply -f manifest/user_service/
kubectl apply -f manifest/user/
kubectl apply -f manifest/admin/
kubectl apply -f manifest/ingress/
```

Adjust the execution order according to resource dependencies in the manifests.

Verify:

```bash
kubectl get deployments -A
kubectl get pods -A
kubectl get services -A
kubectl get ingress -A
```

---

## Deployment Strategies

This project implements three deployment strategies using separate Helm charts.

### 1. Rolling Update Deployment

Directory:

```text
rolling-helm/
```

Rolling Updates gradually replace existing application pods with new versions.

Features:

- Kubernetes Deployment rolling updates.
- Configurable rollout behavior.
- Application availability during updates.
- Helm-based application management.
- Kubernetes health checks.

Install:

```bash
helm lint rolling-helm/

helm upgrade --install minishop rolling-helm/ \
  --namespace minishop \
  --create-namespace
```

Verify:

```bash
kubectl get deployments -n minishop
kubectl rollout status deployment/<DEPLOYMENT_NAME> -n minishop
```

### 2. Canary Deployment

Directory:

```text
canary-helm/
```

Canary deployment introduces a new application version alongside the stable version.

Istio manages traffic distribution between the versions.

Features:

- Stable and Canary deployments.
- Istio DestinationRule.
- Istio VirtualService.
- Weighted traffic distribution.
- Gradual application rollout.

Install:

```bash
helm lint canary-helm/

helm upgrade --install minishop canary-helm/ \
  --namespace minishop \
  --create-namespace
```

Verify:

```bash
kubectl get deployments -n minishop
kubectl get virtualservices -n minishop
kubectl get destinationrules -n minishop
```

### 3. Blue-Green Deployment

Directory:

```text
blue-green-helm/
```

Blue-Green deployment maintains two application versions.

- Blue represents one application version.
- Green represents the alternative application version.

Istio manages traffic routing between the versions.

Features:

- Separate Blue and Green deployments.
- Istio traffic management.
- DestinationRule subsets.
- VirtualService routing.
- Preview and production traffic management.

Install:

```bash
helm lint blue-green-helm/

helm upgrade --install minishop blue-green-helm/ \
  --namespace minishop \
  --create-namespace
```

Verify:

```bash
kubectl get deployments -n minishop
kubectl get virtualservices -n minishop
kubectl get destinationrules -n minishop
```

> **Important:** These commands assume the charts' defaults are suitable for the target cluster. Configure values and required Secrets before installation. Canary and Blue-Green deployments require a working Istio installation and compatible traffic-routing configuration.

---

## Network Security

Kubernetes NetworkPolicies are used to control communication between application components.

The project includes policies for:

- Default-deny traffic.
- DNS access.
- Admin panel communication.
- User panel communication.
- Product service communication.
- User service communication.
- Database connectivity.

Inspect policies:

```bash
kubectl get networkpolicies -A
```

Describe a policy:

```bash
kubectl describe networkpolicy <POLICY_NAME> -n <NAMESPACE>
```

NetworkPolicy enforcement requires a compatible CNI implementation.

### Security Recommendations

- Never commit production credentials.
- Use Kubernetes Secrets or an appropriate external secret-management solution.
- Apply least-privilege IAM policies.
- Restrict Kubernetes API access.
- Review security-group ingress and egress rules.
- Restrict database access to trusted sources.

---

## Verification and Monitoring

Use the following commands to inspect the deployment.

### Kubernetes Resources

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get deployments -A
kubectl get services -A
kubectl get ingress -A
kubectl get networkpolicies -A
```

### Helm Releases

```bash
helm list -A
```

### Istio Resources

```bash
kubectl get virtualservices -A
kubectl get destinationrules -A
kubectl get pods -n istio-system
```

### Application Logs

```bash
kubectl logs <POD_NAME> -n <NAMESPACE>
```

### Application Events

```bash
kubectl get events -A \
  --sort-by=.metadata.creationTimestamp
```

---

## Troubleshooting

| Problem | Possible Solution |
|---|---|
| AWS authentication failure | Verify AWS credentials and IAM permissions. |
| Terraform provisioning failure | Check variables, provider configuration, and AWS service quotas. |
| EKS nodes not joining | Inspect node IAM roles, security groups, subnet routing, and cluster connectivity. |
| Kubernetes authentication failure | Refresh kubeconfig and verify the AWS identity. |
| ImagePullBackOff | Verify image repository, tag, and registry authentication. |
| CrashLoopBackOff | Inspect container logs, environment variables, and health probes. |
| Ingress not working | Verify the ingress controller, IngressClass, and backend Service. |
| Helm deployment failure | Run `helm lint` and inspect rendered templates. |
| Canary traffic not routing | Verify Istio VirtualService, DestinationRule, and subset labels. |
| Blue-Green traffic issue | Verify active destination, subset selectors, and service endpoints. |
| Database connection failure | Check credentials, network policies, DNS, and database access rules. |

---

## Cleanup

Infrastructure and application resources should be removed in dependency order.

### 1. Remove Helm Releases

Remove the releases that were installed:

```bash
helm uninstall minishop -n minishop
```

If you installed multiple deployment strategies, check all Helm releases first:

```bash
helm list -A
```

### 2. Remove Kubernetes Resources

Delete any resources deployed separately through raw manifests.

```bash
kubectl delete -f manifest/ingress/
kubectl delete -f manifest/admin/
kubectl delete -f manifest/user/
kubectl delete -f manifest/user_service/
kubectl delete -f manifest/product_service/
kubectl delete -f manifest/networkpolicies/
```

### 3. Destroy Terraform Infrastructure

Destroy infrastructure in reverse dependency order:

```text
Worker Nodes
     |
EKS Control Plane
     |
VPC and Networking
```

Run the following from each Terraform component directory:

```bash
terraform plan -destroy
terraform destroy
```

Review every destroy plan before confirming.

> **Warning:** Destroying infrastructure may permanently remove cloud resources and associated data. Back up anything that must be retained.

---

## Documentation

Each major component has its own README containing detailed setup and configuration instructions.

| Component | Documentation |
|---|---|
| Terraform | [terraform/README.md](terraform/README.md) |
| VPC | [terraform/vpc/README.md](terraform/vpc/README.md) |
| EKS Control Plane | [terraform/master/README.md](terraform/master/README.md) |
| Worker Nodes | [terraform/worker/README.md](terraform/worker/README.md) |
| Ansible | [ansible/README.md](ansible/README.md) |
| Kubernetes Manifests | [manifest/README.md](manifest/README.md) |
| Rolling Update | [rolling-helm/README.md](rolling-helm/README.md) |
| Canary Deployment | [canary-helm/README.md](canary-helm/README.md) |
| Blue-Green Deployment | [blue-green-helm/README.md](blue-green-helm/README.md) |

---

## Official Documentation

- [Amazon EKS](https://docs.aws.amazon.com/eks/)
- [Terraform](https://developer.hashicorp.com/terraform/docs)
- [Ansible](https://docs.ansible.com/)
- [Kubernetes](https://kubernetes.io/docs/)
- [Helm](https://helm.sh/docs/)
- [Istio](https://istio.io/latest/docs/)
- [AWS CLI](https://docs.aws.amazon.com/cli/)

---

## Project Summary

MiniShop – End-to-End DevOps Implementation demonstrates the practical application of Infrastructure as Code, configuration automation, container orchestration, Kubernetes security, and advanced deployment strategies.

The project provides a foundation for understanding how microservices-based applications can be provisioned, deployed, managed, and updated in a cloud-native environment.