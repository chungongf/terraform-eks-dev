terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws         = { source = "hashicorp/aws", version = "~> 5.60" }
    kubernetes  = { source = "hashicorp/kubernetes", version = "~> 2.33" }
    helm        = { source = "hashicorp/helm", version = "~> 2.13" }
  }
}

provider "aws" {
  region  = var.aws_region
  # profile = var.aws_profile
}

provider "kubernetes" {
  host                   = try(module.eks.cluster_endpoint, null)
  cluster_ca_certificate = try(base64decode(module.eks.cluster_certificate_authority_data), null)
  token                  = try(data.aws_eks_cluster_auth.this.token, null)
}

provider "helm" {
  kubernetes {
    host                   = try(module.eks.cluster_endpoint, null)
    cluster_ca_certificate = try(base64decode(module.eks.cluster_certificate_authority_data), null)
    token                  = try(data.aws_eks_cluster_auth.this.token, null)
  }
}

data "aws_eks_cluster" "this" { name = try(module.eks.cluster_name, "") }
data "aws_eks_cluster_auth" "this" { name = try(module.eks.cluster_name, "") }
