data "aws_vpc" "minishop-vpc" {
  filter {
    name   = "tag:Name"
    values = ["minishop-vpc"]
  }
}
data "aws_subnets" "private-subnet" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.minishop-vpc.id]
  }
  filter {
    name   = "tag:Tag"
    values = ["PrivateSubnet"]
  }
}
data "aws_eks_cluster" "minishop-cluster" {
  name = var.eks-cluster-name
}
data "aws_iam_role" "node-role" {
  name = var.eks-node-role
}

data "aws_iam_role" "cluster-role" {
  name = var.eks-cluster-role
}

data "aws_eks_addon_version" "vpc-cni" {
  addon_name         = "vpc-cni"
  kubernetes_version = data.aws_eks_cluster.minishop-cluster.version
  most_recent        = true
}

data "aws_eks_addon_version" "coredns" {
  addon_name         = "coredns"
  kubernetes_version = data.aws_eks_cluster.minishop-cluster.version
  most_recent        = true
}

data "aws_eks_addon_version" "kube-proxy" {
  addon_name         = "kube-proxy"
  kubernetes_version = data.aws_eks_cluster.minishop-cluster.version
  most_recent        = true
}

data "aws_eks_addon_version" "ebs-csi" {
  addon_name         = "aws-ebs-csi-driver"
  kubernetes_version = data.aws_eks_cluster.minishop-cluster.version
  most_recent        = true
}

data "aws_eks_addon_version" "pod-identity" {
  addon_name         = "eks-pod-identity-agent"
  kubernetes_version = data.aws_eks_cluster.minishop-cluster.version
  most_recent        = true
}

data "aws_ami" "eks-node-ami" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name = "name"

    values = [
      "amazon-eks-node-al2023-x86_64-standard-*"
    ]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}