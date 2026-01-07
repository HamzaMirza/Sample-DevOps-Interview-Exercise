include "parent" {
  path = find_in_parent_folders()
}

include "env" {
  path = find_in_parent_folders("env.hcl")
}

include "provider" {
  path = find_in_parent_folders("provider.hcl")
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules/newrelic"
}

inputs = {
  app_name    = "malai"
  environment = local.environment
}

