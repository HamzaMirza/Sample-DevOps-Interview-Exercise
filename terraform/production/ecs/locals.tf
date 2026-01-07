locals {
  logging = "OVERRIDE"
  cluster_setting = [
    {
      name  = "containerInsights"
      value = "enabled"
    }
  ]
  cpu           = 1024
  memory        = 4097
  app_name      = "malai"
  imagetag      = "1.0.0"
  containerPort = 8080
  cloudwatch = {
    log_retention_days = 7
  }
  min_replica           = 1
  max_replica           = 3
  target_cpu_percentage = 70
  scale_in_cooldown     = 300
  scale_out_cooldown    = 60
}