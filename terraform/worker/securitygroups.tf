resource "aws_security_group" "minishop-worker-sg" {

  name_prefix = "minishop-worker-sg-"

  description = "Security group for minishop EKS worker nodes"

  vpc_id = data.aws_vpc.minishop-vpc.id

  ingress {
    description = "Worker node internal communication"

    from_port = 0
    to_port   = 0
    protocol  = "-1"

    self = true
  }

  # HTTPS communication from EKS control plane
  ingress {
    description = "EKS control plane communication"

    from_port = 443
    to_port   = 443
    protocol  = "tcp"

    security_groups = [
      data.aws_eks_cluster.minishop-cluster.vpc_config[0].cluster_security_group_id
    ]
  }

  # Outbound traffic
  egress {
    description = "Allow outbound traffic"

    from_port = 0
    to_port   = 0
    protocol  = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "minishop-worker-sg"
  }
}