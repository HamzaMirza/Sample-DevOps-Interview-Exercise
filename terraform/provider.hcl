generate "provider_aws" {
  path      = "generated_provider_aws.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    provider "aws" {
    region = local.region
    profile = local.profile
    default_tags {
        tags = {
        Environment = local.environment
        managed_by = "terraform"
        terraformPath="aws/${path_relative_to_include()}"
        }
    }
    }
EOF
}

generate "provider_newrelic" {
  path      = "generated_provider_newrelic.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    provider "newrelic" {
      account_id = var.newrelic_account_id
      api_key    = var.newrelic_api_key
      region     = "US"
    }
EOF
}
