# Auto Scaling Target
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = local.max_replica
  min_capacity       = local.min_replica
  resource_id        = "service/${module.ecs.cluster_name}/${aws_ecs_service.malai.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

#Auto Scaling Policy

resource "aws_appautoscaling_policy" "ecs_policy" {
  name               = "${local.environment}-${local.app_name}-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace
  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = local.target_cpu_percentage
    scale_in_cooldown  = local.scale_in_cooldown
    scale_out_cooldown = local.scale_out_cooldown
  }
}