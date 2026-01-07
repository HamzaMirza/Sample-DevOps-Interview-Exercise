dependency "dep_network" {
  config_path = "${get_terragrunt_dir()}/../network"
  mock_outputs = {
    network = {
      vpc = {
        vpc_id          = "vpc-01234567890123456"
        private_subnets = ["10.0.1.0/24"]
        public_subnets  = ["10.0.4.0/24"]
      }
      ssh_key_default = "ssh-key-default"
    }
  }
}

inputs = {
  network = dependency.dep_network.outputs.network
}

generate "network" {
  path      = "generated_network.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
    variable "network" {
    description = "Network configuration based on ./network/"
    }
    locals {
        network = jsondecode(tostring(var.network))
    }
EOF
}