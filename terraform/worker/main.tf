resource "aws_eks_node_group" "minishop-node-group" {

  cluster_name = data.aws_eks_cluster.minishop-cluster.name

  node_group_name = var.eks-node-group-name

  node_role_arn = data.aws_iam_role.node-role.arn

  subnet_ids = data.aws_subnets.private-subnet.ids

  capacity_type = "ON_DEMAND"

  # Launch Template Configuration
  launch_template {

    id = aws_launch_template.minishop-launch-template.id

    version = tostring(
      aws_launch_template.minishop-launch-template.latest_version
    )
  }

  # Node Scaling
  scaling_config {

    desired_size = 3

    max_size = 5

    min_size = 3
  }

  # Rolling Update
  update_config {

    max_unavailable = 1
  }

  # Kubernetes Labels
  labels = {
    Name = "minishop-node-group"
  }

  # Dependencies
  depends_on = [

    aws_iam_role_policy_attachment.node-AmazonEC2ContainerRegistryReadOnly,

    aws_iam_role_policy_attachment.node-AmazonEKSWorkerNodePolicy,

    aws_iam_role_policy_attachment.node-AmazonEKS_CNI_Policy
  ]

  tags = {
    Name = "minishop-node-group"
  }
}