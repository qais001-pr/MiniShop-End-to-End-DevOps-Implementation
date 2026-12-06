variable "region" {
  default = "ap-south-1"
}
variable "eks-cluster-name" {
  default = "minishop-eks-cluster"
}
variable "eks-node-group-name" {
  default = "minishop-eks-cluster-node-group"
}

variable "eks-node-role" {
  default = "minishop-eks-node-role"
}


variable "eks-cluster-role" {
  default = "minishop-eks-cluster-role"
}

