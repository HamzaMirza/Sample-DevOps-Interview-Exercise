module "ecs" {
  source       = "terraform-aws-modules/ecs/aws"
  version      = "6.0.0"
  cluster_name = local.name
  cluster_configuration = {
    logging = local.logging
    log_configuration = {
      cloud_watch_log_group_name = aws_cloudwatch_log_group.app_logs.name
    }
  }
  cluster_setting = local.cluster_setting

}

resource "aws_ecs_task_definition" "malai" {
  family                   = "${local.environment}-${local.app_name}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = local.cpu
  memory                   = local.memory
  execution_role_arn       = aws_iam_role.task_execution.arn
  task_role_arn            = aws_iam_role.task.arn
  container_definitions = jsonencode([{
    name      = local.app_name
    image     = "${local.ecr.repository_url}:${local.imagetag}"
    essential = true
    portMapping = [{
      containerPort = local.containerPort
      protocol      = "tcp"
    }]
    environment = [
      {
        name  = "ENVIRONMENT"
        value = local.environment
      },
      {
        name  = "PORT"
        value = tostring(local.containerPort)
      }
    ]
    log_configuration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws.cloud_watch_log_group.app_logs.name
        "awslogs-region"        = local.region
        "awslogs=stream-prefix" = "ecs"
      }
    }
    healthCheck = {
      command     = ["CMD-SHELL", "curl -f http://localhost:${local.containerPort}/health || exit 1"]
      interval    = 30
      timeout     = 5
      retrues     = 3
      startPeriod = 60
    }
  }])

}

#ECS Service

resource "aws_ecs_service" "malai" {
  name            = "${local.environment}-${local.app_name}-service"
  cluster         = module.ecs.cluster_id
  task_definition = aws_ecs_task_definition.malai.arn
  desired_count   = local.min_replica
  launch_type     = "FARGATE"
  network_configuration {
    subnets          = local.network.network.private_subnets_ids
    security_groups  = local.network.security_groups_ecs
    assign_public_ip = false
  }
  load_balancer {
    target_group_arn = module.alb.target_groups
    container_name   = local.app_name
    container_port   = local.containerPort
  }
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [desired_count]
  }
  depends_on = [
    aws_appautoscaling_target.ecs_target,
    aws_appautoscaling_policy.ecs_policy
  ]
}

