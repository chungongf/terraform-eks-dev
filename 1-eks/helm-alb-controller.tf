resource "kubernetes_service_account" "alb_controller" {
  count = var.enable_aws_load_balancer_controller ? 1 : 0
  metadata {
    name      = var.alb_controller_sa_name
    namespace = var.alb_controller_namespace
    annotations = { "eks.amazonaws.com/role-arn" = module.irsa_alb_controller[0].iam_role_arn }
    labels = { "app.kubernetes.io/name" = "aws-load-balancer-controller" }
  }
}

resource "helm_release" "alb_controller" {
  count      = var.enable_aws_load_balancer_controller ? 1 : 0
  name       = "aws-load-balancer-controller"
  namespace  = var.alb_controller_namespace
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = var.alb_controller_chart_version
  wait       = true
  timeout    = 600

  set { name = "serviceAccount.create"; value = "false" }
  set { name = "serviceAccount.name";   value = var.alb_controller_sa_name }
  set { name = "clusterName";           value = module.eks.cluster_name }
  set { name = "region";                value = var.aws_region }
  set { name = "vpcId";                 value = module.vpc.vpc_id }

  depends_on = [ module.irsa_alb_controller, module.eks ]
}
