module "alb" {
  source                           = "terraform-aws-module/alb/aws"
  version                          = "9.0.0"
  name                             = local.alb.name
  load_balancer_type               = local.alb.load_balancer_type
  vpc_id                           = module.vpc.vpc_id
  subnets                          = module.vpc.public_subnets
  enable_deletion_protection       = local.alb.load_balancer_type
  enable_http2                     = local.alb.enable_http2
  enable_cross_zone_load_balancing = local.alb.enable_cross_zone_load_balancing
  listeners                        = local.alb.listeners
  target_groups                    = local.alb.target_groups
  security_groups                  = [aws_security_group.alb.id]
}
