# Production EKS on AWS with Terraform

This repo stands up a production-grade EKS cluster using:
- S3 remote state + DynamoDB state locking
- VPC, EKS, managed node groups
- IRSA and Helm-managed add-ons:
  - AWS Load Balancer Controller
  - Cluster Autoscaler
  - ExternalDNS
- Optional SSM-only bastion
- Sample namespace/RBAC, app, and ALB Ingress

## Prereqs
- Terraform >= 1.5
- AWS CLI configured (role or profile with sufficient perms)
- Route53 hosted zone (if using ExternalDNS and Ingress)
- ACM certificate in cluster/ALB region for your domain

## Quick start

### 1) Bootstrap backend (S3 + DynamoDB)
Edit `0-backend-bootstrap/terraform.tfvars`:
```hcl
aws_region        = "us-east-1"
state_bucket_name = "my-company-tf-state-prod"
lock_table_name   = "my-company-tf-locks"
```

Apply:
```bash
cd 0-backend-bootstrap
terraform init
terraform apply
```

### 2) Configure EKS stack backend
Edit `1-eks/backend.tf` to use the bucket/table from step 1:
```hcl
bucket         = "my-company-tf-state-prod"
dynamodb_table = "my-company-tf-locks"
region         = "us-east-1"
key            = "eks/prod/terraform.tfstate"
```

### 3) Configure EKS variables
Update `1-eks/terraform.tfvars` (CIDRs, AZs, domain filters, etc.). For ALB TLS, set the ACM certificate in `manifests/ingress-web.yaml`.

### 4) Deploy EKS
```bash
cd ../1-eks
terraform init
terraform plan
terraform apply
```

### 5) Configure kubectl
```bash
aws eks update-kubeconfig --name <cluster_name_output> --region <aws_region>
```

### 6) Deploy sample namespace, app, and ingress
```bash
kubectl apply -f ../manifests/namespace-rbac.yaml
kubectl apply -f ../manifests/web-deployment.yaml
# Edit manifests/ingress-web.yaml: set host + ACM ARN
kubectl apply -f ../manifests/ingress-web.yaml
```

ExternalDNS will create the Route53 record for your host once the ALB becomes Ready.

## Notes
- Default: **private EKS endpoint** (set `cluster_endpoint_public_access = true` if you need public).
- IRSA used for all add-ons (least privilege).
- Keep `.terraform.lock.hcl` committed; **never** commit `.terraform/` or state files.

## CI (optional)
`.github/workflows/terraform-ci.yml` runs fmt + validate on pushes/PRs.

## Troubleshooting
- **GitHub rejects push for large files**: If you ever accidentally commit `.terraform/`:
  1) Ensure `.gitignore` contains `**/.terraform/**`
  2) `git rm -r --cached .terraform`
  3) If history already contains large blobs, rewrite with `git filter-repo`:
     ```bash
     python -m pip install --user git-filter-repo
     git filter-repo --path-glob '**/.terraform/**' --invert-paths --force
     git push origin main --force
     ```
All set! I packaged everything into a push-ready folder.

Download the repo (zip): eks-prod.zip

After downloading:

Unzip, cd eks-prod/0-backend-bootstrap, run terraform init && terraform apply.

Edit 1-eks/backend.tf with your bucket/table names from the bootstrap output.

Edit 1-eks/terraform.tfvars (CIDRs, AZs, etc.).

cd ../1-eks && terraform init && terraform apply.

Update manifests/ingress-web.yaml with your ACM cert ARN + hostname, then kubectl apply -f manifests/....

If you want me to pre-fill your actual bucket/table/ACM ARN and domain into the files and repackage, tell me the values and I’ll update the zip.