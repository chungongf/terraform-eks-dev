# Global
variable "project"     { type = string }
variable "environment" { type = string }
variable "aws_region"  { type = string }
variable "aws_profile" { type = string, default = null }

# VPC
variable "vpc_cidr"             { type = string }
variable "azs"                  { type = list(string) }
variable "public_subnet_cidrs"  { type = list(string) }
variable "private_subnet_cidrs" { type = list(string) }
variable "enable_nat"           { type = bool, default = true }

# EKS
variable "cluster_version" { type = string, default = "1.30" }
variable "cluster_endpoint_public_access" { type = bool, default = false }
variable "cluster_endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}
variable "node_instance_types" { type = list(string), default = ["m6i.large"] }
variable "desired_size" { type = number, default = 3 }
variable "min_size"     { type = number, default = 3 }
variable "max_size"     { type = number, default = 6 }
variable "common_tags"  { type = map(string), default = {} }

# Add-on toggles/versions
variable "enable_aws_load_balancer_controller" { type = bool, default = true }
variable "enable_cluster_autoscaler"           { type = bool, default = true }
variable "enable_external_dns"                 { type = bool, default = true }
variable "enable_bastion"                      { type = bool, default = false }

variable "alb_controller_chart_version" { type = string, default = "1.8.1" }
variable "autoscaler_chart_version"     { type = string, default = "9.37.0" }
variable "external_dns_chart_version"   { type = string, default = "1.15.0" }

variable "alb_controller_namespace" { type = string, default = "kube-system" }
variable "alb_controller_sa_name"   { type = string, default = "aws-load-balancer-controller" }

variable "autoscaler_namespace" { type = string, default = "kube-system" }
variable "autoscaler_sa_name"   { type = string, default = "cluster-autoscaler" }

variable "external_dns_namespace"     { type = string, default = "kube-system" }
variable "external_dns_sa_name"       { type = string, default = "external-dns" }
variable "external_dns_txt_owner_id"  { type = string, default = "eks-external-dns" }
variable "external_dns_domain_filters" { type = list(string), default = [] } # ["example.com"]
variable "route53_zone_ids"            { type = list(string), default = [] } # ["Z123..."]

# Bastion
variable "bastion_instance_type" { type = string, default = "t3.micro" }
variable "bastion_ami"           { type = string, default = null }
variable "bastion_subnet_id"     { type = string, default = null }
