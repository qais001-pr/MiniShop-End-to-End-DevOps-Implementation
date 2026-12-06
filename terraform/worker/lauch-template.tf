resource "aws_launch_template" "minishop-launch-template" {

  name_prefix = "minishop-eks-"

  instance_type = "t3.medium"

  # Security Groups
  vpc_security_group_ids = [
    aws_security_group.minishop-worker-sg.id,
    data.aws_eks_cluster.minishop-cluster.vpc_config[0].cluster_security_group_id
  ]

  # Root Volume Configuration
  block_device_mappings {

    device_name = "/dev/xvda"

    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      delete_on_termination = true
      encrypted             = true
    }
  }

  # EC2 Instance Tags
  tag_specifications {

    resource_type = "instance"

    tags = {
      Name = "minishop-worker-node"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}