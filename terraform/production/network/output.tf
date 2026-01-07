output "network" {
  value = {
    vpc = module.vpc
    network = {
      private_subnets_ids = module.vpc.private_subnets
      public_subnets_ids  = module.vpc.public_subnets
    }
    loadbalancer = {
      arn            = module.alb.arn
      dns            = module.alb.dns
      security_group = module.alb.security_group_id
      target_groups  = module.alb.target_group_arns
    }
    security_groups_ecs = concat(
      [aws_security_group.ecs.id]
    )
    ssh_key_default = aws_key_pair.ssh_key_default.key_name
  }
}