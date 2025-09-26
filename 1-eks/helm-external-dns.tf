resource "kubernetes_service_account" "external_dns" {
  count = var.enable_external_dns ? 1 : 0
  metadata {
    name      = var.external_dns_sa_name
    namespace = var.external_dns_namespace
    annotations = { "eks.amazonaws.com/role-arn" = module.irsa_external_dns[0].iam_role_arn }
    labels = { "app.kubernetes.io/name" = "external-dns" }
  }
}

resource "helm_release" "external_dns" {
  count      = var.enable_external_dns ? 1 : 0
  name       = "external-dns"
  namespace  = var.external_dns_namespace
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  version    = var.external_dns_chart_version
  wait       = true
  timeout    = 600

  set { name = "serviceAccount.create"; value = "false" }
  set { name = "serviceAccount.name";   value = var.external_dns_sa_name }
  set { name = "provider";              value = "aws" }
  set { name = "policy";                value = "upsert-only" }
  set { name = "registry";              value = "txt" }
  set { name = "txtOwnerId";            value = var.external_dns_txt_owner_id }
  set { name = "logLevel";              value = "info" }

  dynamic "set" {
    for_each = toset(var.external_dns_domain_filters)
    content {
      name  = "domainFilters[${set.key}]"
      value = set.value
    }
  }

  depends_on = [ module.irsa_external_dns, module.eks ]
}
