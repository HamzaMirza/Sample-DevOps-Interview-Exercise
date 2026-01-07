resource "aws_security_group" "alb" {
  name        = "${local.environment}-alb-sg"
  description = "Security group for application load balancer"
  vpc_id      = module.vpc.vpc_id
  dynamic "ingress" {
    for_each = toset([80, 443])
    content {
      description = "Traffic from the internet on port ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }

  }
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "aws_security_group" "ecs" {
  name        = "${local.environment}-ecs-sg"
  description = "Security group for application to communicate with the load balancer"
  vpc_id      = module.vpc.vpc_id
  dynamic "ingress" {
    for_each = toset(local.application_ports)
    content {
      description     = "Traffic from the ALB on port ${ingress.value}"
      from_port       = ingress.value
      to_port         = ingress.value
      protocol        = "tcp"
      security_groups = [aws_security_group.alb.id]
    }

  }
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}