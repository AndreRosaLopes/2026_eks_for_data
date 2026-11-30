# EKS add-ons, in their own root applied after the m6a.large NodePool and before Velero, so their
# pods are the first ones on m6a.large nodes (D-099). Snapshot controller for CSI volume snapshots,
# which Velero needs, not included in Auto Mode (D-076, D-084); metrics-server for the Metrics API
# (kubectl top, HPA, VPA), not included either (D-090)
resource "aws_eks_addon" "snapshot_controller" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "snapshot-controller"
  addon_version = "v8.7.0-eksbuild.4"
}

resource "aws_eks_addon" "metrics_server" {
  cluster_name  = data.aws_eks_cluster.this.name
  addon_name    = "metrics-server"
  addon_version = "v0.9.1-eksbuild.2"
}
