generate "locals" {
  path      = "generated_locals.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    locals {
        environment = "production"
        region = "us-east-1"
        profile = "test"
        vpc_cidr = "10.0.0.0/16"
        azs = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
EOF
}