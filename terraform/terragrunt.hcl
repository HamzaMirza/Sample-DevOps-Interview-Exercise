generate "backend" {
  path      = "generated_backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    terraform {
        backend "s3" {
            bucket = "terraform-state"
            key = "${path_relative_to_include()}/terraform.tfstate"
            region = "us-east-1"
            dynamodb_table = "terraform"
        }
    }
EOF
}