
resource "aws_eks_addon" "coredns-addons" {
  cluster_name                = data.aws_eks_cluster.minishop-cluster.name
  addon_name                  = "coredns"
  addon_version               = data.aws_eks_addon_version.coredns.version
  resolve_conflicts_on_update = "PRESERVE"
}


resource "aws_eks_addon" "vpc-cni-addons" {
  cluster_name                = data.aws_eks_cluster.minishop-cluster.name
  addon_name                  = "vpc-cni"
  addon_version               = data.aws_eks_addon_version.vpc-cni.version
  resolve_conflicts_on_update = "PRESERVE"
}

resource "aws_eks_addon" "kube-proxy-addons" {
  cluster_name                = data.aws_eks_cluster.minishop-cluster.name
  addon_name                  = "kube-proxy"
  addon_version               = data.aws_eks_addon_version.kube-proxy.version
  resolve_conflicts_on_update = "PRESERVE"
}

resource "aws_eks_addon" "ebs-csi-addons" {
  cluster_name                = data.aws_eks_cluster.minishop-cluster.name
  addon_name                  = "aws-ebs-csi-driver"
  addon_version               = data.aws_eks_addon_version.ebs-csi.version
  resolve_conflicts_on_update = "PRESERVE"
}

resource "aws_eks_addon" "pod-identity-addons" {
  cluster_name                = data.aws_eks_cluster.minishop-cluster.name
  addon_name                  = "eks-pod-identity-agent"
  addon_version               = data.aws_eks_addon_version.pod-identity.version
  resolve_conflicts_on_update = "PRESERVE"
}
