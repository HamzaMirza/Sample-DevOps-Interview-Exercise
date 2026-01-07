resource "aws_eip" "nat_eip" {
  domain = "vpc"
  count  = 1
}

module "vpc" {
  source                 = "terraform-aws-modules/vpc/aws"
  version                = "5.0.0"
  name                   = local.environment
  cidr                   = local.vpc_cidr
  azs                    = local.azs
  private_subnets        = local.private_subnets
  public_subnets         = local.public_subnets
  enable_nat_gateway     = true
  single_nat_gateway     = false
  one_nat_gateway_per_az = true
  reuse_nat_ips          = true
  external_nat_ips       = aws_eip.nat_eip.*.id
  enable_vpn_gateway     = false
  enable_dns_hostnames   = true
  enable_dns_support     = true
}

resource "aws_key_pair" "ssh_key_default" {
  key_name   = "ssh-key-default"
  public_key = "public key here" ## better to use sops to encrypt the public key, but for now we will just use a placeholder for simplicity
}