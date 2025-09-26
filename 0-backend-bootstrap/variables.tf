variable "aws_region" { type = string }
variable "aws_profile" { type = string, default = null }

variable "state_bucket_name" { type = string }   # e.g. "my-company-tf-state-prod"
variable "lock_table_name"   { type = string }   # e.g. "my-company-tf-locks"

variable "common_tags" { type = map(string), default = {} }
