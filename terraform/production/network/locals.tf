locals {
  private_subnets   = ["10.0.1.0/24"]
  public_subnets    = ["10.0.10.0/24"]
  application_ports = [8080]
  alb = {
    name                             = "${local.environment}-alb"
    load_balancer_type               = "application"
    enable_deletion_protection       = false
    enable_http2                     = true
    enable_cross_zone_load_balancing = true
    listeners = {
      http = {
        port        = 80
        protocol    = "HTTP"
        action_type = "redirect"
        redirect = {
          port        = 443
          protocol    = "HTTPS"
          status_code = "HTTPS_301"
        }
      },
      https = {
        port            = 443
        protocol        = "HTTPS"
        certificate_arn = "arn_here"
        forward = {
          target_group_key = "mal_ai"
        }
      }
    }
    target_groups = {
      mal_ai = {
        name                 = "${local.environment}-mal_ai-tg"
        backend_protocol     = "HTTP"
        backend_port         = "8080" # Must match ECS container port
        deregistration_delay = 10
        health_check = {
          enabled             = true
          interval            = 30
          path                = "/health"
          port                = "traffic-port"
          healthy_threshold   = 3
          unhealthy_threshold = 3
          timeout             = 6
          protocol            = "HTTP"
          matcher             = "200-399"
        }
      }
    }
  }
}