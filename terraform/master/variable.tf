variable "region" {
  default = "ap-south-1"
}

variable "eks-name" {
  default = "minishop-eks-cluster"
}

variable "eks-version" {
  default = "1.37"
}

variable "eks-node-role" {
  default = "minishop-eks-node-role"
}

variable "eks-cluster-role" {
  default = "minishop-eks-cluster-role"
}

variable "eks_admin_principal_arn" {
  type        = string
  description = "IAM user or role ARN for EKS administration"
}