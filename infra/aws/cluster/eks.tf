# Operator's public IP, as AWS sees it; it restricts the EKS API (D-012)
data "http" "operator_ip" {
  url = "https://checkip.amazonaws.com"
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.29.0"

  name               = local.name
  kubernetes_version = "1.36"

  # Auto Mode with the general-purpose pool only (D-006)
  compute_config = {
    enabled    = true
    node_pools = ["general-purpose"]
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Public API restricted to the operator's IP, detected at plan time (D-012)
  endpoint_public_access       = true
  endpoint_public_access_cidrs = ["${chomp(data.http.operator_ip.response_body)}/32"]

  # Access entries only; the caller of Terraform becomes cluster admin
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  # OIDC provider for IRSA (D-008)
  enable_irsa = true

  # EKS default envelope encryption, no customer KMS key (D-014)
  create_kms_key    = false
  encryption_config = null

  # Snapshot controller for CSI volume snapshots, not included in Auto Mode (D-076, D-084);
  # metrics-server for the Metrics API (kubectl top, HPA, VPA), not included either (D-090)
  addons = {
    snapshot-controller = {
      addon_version = "v8.7.0-eksbuild.4"
    }
    metrics-server = {
      addon_version = "v0.9.1-eksbuild.2"
    }
  }
}
