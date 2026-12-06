output "eks_ami_id" {
  value = data.aws_ami.eks-node-ami.id
}
output "security_group_id" {
  value = aws_security_group.minishop-worker-sg.id
}
output "launch_template_id" {
  value = aws_launch_template.minishop-launch-template.id
}
output "launch_template_latest_version" {
  value = aws_launch_template.minishop-launch-template.latest_version
}