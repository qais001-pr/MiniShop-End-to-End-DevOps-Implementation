output "vpc-id" {
  value = data.aws_vpc.minishop-vpc.id
}
output "private-subnet-ids" {
  value = data.aws_subnets.private-subnet.ids
}
output "eks-cluster-name" {
  value = aws_eks_cluster.minishop-eks-cluster.name
}
output "vpc-name" {
  value = data.aws_vpc.minishop-vpc.tags.Name
}