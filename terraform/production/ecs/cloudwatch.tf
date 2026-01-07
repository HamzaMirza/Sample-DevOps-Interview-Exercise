# CloudWatch Log Group

resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/ecs/${local.environment}/${local.app_name}"
  retention_in_days = local.cloudwatch.log_retention_days
}

# IAM Roles Task Execution Role

resource "aws_iam_role" "task_execution" {
  name = "${local.environment}-${local.app_name}-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}


resource "aws_lam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}


resource "aws_iam_role_policy" "task_execution_logs" {

  name = "${local.environment}-${local.app_name}-task-execution-logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogStream",
        "logs: PutLogEvents"
      ]
      Resource = "arn:aws:logs:*:${data.aws_caller_identity.current.account_id} :log-group:${aws_cloudwatch_log_group.app_logs.name}:*"
    }]
  })

  role = aws_iam_role.task_execution.id
}


# IAM Roles Task  Role

resource "aws_iam_role" "task" {
  name = "${local.environment}-${local.app_name}-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}


resource "aws_iam_role_policy" "task" {

  name = "${local.environment}-${local.app_name}-task-logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogStream",
        "logs: PutLogEvents"
      ]
      Resource = "arn:aws:logs:*:${data.aws_caller_identity.current.account_id} :log-group:${aws_cloudwatch_log_group.app_logs.name}:*"
    }]
  })

  role = aws_iam_role.task.id
}