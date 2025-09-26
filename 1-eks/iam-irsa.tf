module "irsa_alb_controller" {
  count   = var.enable_aws_load_balancer_controller ? 1 : 0
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.39"

  role_name                              = "${local.name}-alb-controller"
  attach_load_balancer_controller_policy = true
  oidc_providers = {
    this = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${var.alb_controller_namespace}:${var.alb_controller_sa_name}"]
    }
  }
  tags = local.tags
}

module "irsa_cluster_autoscaler" {
  count   = var.enable_cluster_autoscaler ? 1 : 0
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.39"

  role_name                        = "${local.name}-cluster-autoscaler"
  attach_cluster_autoscaler_policy = true
  cluster_autoscaler_cluster_name  = module.eks.cluster_name
  oidc_providers = {
    this = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${var.autoscaler_namespace}:${var.autoscaler_sa_name}"]
    }
  }
  tags = local.tags
}

module "irsa_external_dns" {
  count   = var.enable_external_dns ? 1 : 0
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.39"

  role_name                     = "${local.name}-external-dns"
  attach_external_dns_policy    = true
  external_dns_hosted_zone_arns = length(var.route53_zone_ids) > 0 ? [
    for z in var.route53_zone_ids : "arn:aws:route53:::hostedzone/${z}"
  ] : null
  oidc_providers = {
    this = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["${var.external_dns_namespace}:${var.external_dns_sa_name}"]
    }
  }
  tags = local.tags
}
