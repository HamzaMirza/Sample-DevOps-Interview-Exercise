include "parent" {
  path = find_in_parent_folders()
}
include "env" {
  path = find_in_parent_folders("env.hcl")
}
include "provider" {
  path = find_in_parent_folders("provider.hcl")
}

// Network
dependency "dep_network" {
  config_path = "${get_terragrunt_dir()}/../network/"
}

// ECR
dependency "dep_ecr" {
  config_path = "${get_terragrunt_dir()}/../ecr/"
}
inputs = {
  network_0 = dependency.dep_network.outputs.network
  ecr_0     = dependency.dep_ecr.outputs.ecr
}

generate "network" {
  path      = "generated_network.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    variable "network" {
    description = "Network configuration based on ./network/"
    }
    locals {
        network = jsondecode(tostring(var.network_0))
    }
EOF
}

generate "ecr" {
  path      = "generated_ecr.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    variable "ecr" {
    description = "Network configuration based on ./ecr/"
    }
    locals {
        ecr = jsondecode(tostring(var.ecr_0))
    }
EOF
}