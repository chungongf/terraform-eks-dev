resource "kubernetes_service_account" "cluster_autoscaler" {
  count = var.enable_cluster_autoscaler ? 1 : 0
  metadata {
    name      = var.autoscaler_sa_name
    namespace = var.autoscaler_namespace
    annotations = { "eks.amazonaws.com/role-arn" = module.irsa_cluster_autoscaler[0].iam_role_arn }
    labels = { "k8s-addon" = "cluster-autoscaler.addons.k8s.io" }
  }
}

resource "helm_release" "cluster_autoscaler" {
  count      = var.enable_cluster_autoscaler ? 1 : 0
  name       = "cluster-autoscaler"
  namespace  = var.autoscaler_namespace
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  version    = var.autoscaler_chart_version
  wait       = true
  timeout    = 600

  set { name = "rbac.serviceAccount.create"; value = "false" }
  set { name = "rbac.serviceAccount.name";   value = var.autoscaler_sa_name }
  set { name = "autoDiscovery.clusterName";  value = module.eks.cluster_name }
  set { name = "awsRegion";                  value = var.aws_region }
  set { name = "extraArgs.balance-similar-node-groups"; value = "true" }
  set { name = "extraArgs.skip-nodes-with-local-storage"; value = "false" }
  set { name = "extraArgs.scan-interval"; value = "10s" }

  depends_on = [ module.irsa_cluster_autoscaler, module.eks ]
}
