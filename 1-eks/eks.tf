module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.15"

  cluster_name    = "${local.name}-eks"
  cluster_version = var.cluster_version
  tags            = local.tags
  cluster_tags    = local.tags

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  cluster_endpoint_public_access  = var.cluster_endpoint_public_access
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  enable_cluster_creator_admin_permissions = true
  enable_irsa = true

  cluster_enabled_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  cluster_addons = {
    vpc-cni   = { most_recent = true, preserve = true, configuration_values = jsonencode({ env = { ENABLE_PREFIX_DELEGATION = "true" }}) }
    kube-proxy= { most_recent = true, preserve = true }
    coredns   = { most_recent = true, preserve = true }
    aws-ebs-csi-driver = { most_recent = true, preserve = true }
  }

  eks_managed_node_groups = {
    on_demand = {
      ami_type       = "AL2_x86_64"
      instance_types = var.node_instance_types
      desired_size   = var.desired_size
      min_size       = var.min_size
      max_size       = var.max_size
      labels         = { lifecycle = "on-demand" }
      tags           = local.tags
    }
  }
}
