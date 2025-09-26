terraform {
  backend "s3" {
    bucket         = "my-company-tf-state-prod"
    key            = "eks/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "my-company-tf-locks"
    encrypt        = true
  }
}
