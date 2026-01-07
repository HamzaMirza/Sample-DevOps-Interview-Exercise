# Alert Policy
resource "newrelic_alert_policy" "production" {
  name                = "${title(var.environment)} - ${var.app_name} Application"
  incident_preference = "PER_POLICY"
}

# Note: Notification channels should be created manually in New Relic UI
# and then referenced by ID via the notification_channels variable
# This is because notification channels require webhook URLs and other
# sensitive configuration that should be managed separately

# Alert Condition 1: High CPU Utilization
resource "newrelic_nrql_alert_condition" "high_cpu" {
  account_id                   = var.account_id
  policy_id                    = newrelic_alert_policy.production.id
  type                         = "static"
  name                         = "High CPU Utilization - ${title(var.environment)}"
  enabled                      = true
  violation_time_limit_seconds = 300

  nrql {
    query = "SELECT average(cpuPercent) FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' FACET hostname"
  }

  critical {
    operator              = "above"
    threshold             = 80
    threshold_duration    = 300
    threshold_occurrences = "all"
  }

  warning {
    operator              = "above"
    threshold             = 70
    threshold_duration    = 300
    threshold_occurrences = "all"
  }
}

# Alert Condition 2: High Memory Utilization
resource "newrelic_nrql_alert_condition" "high_memory" {
  account_id                   = var.account_id
  policy_id                    = newrelic_alert_policy.production.id
  type                         = "static"
  name                         = "High Memory Utilization - ${title(var.environment)}"
  enabled                      = true
  violation_time_limit_seconds = 300

  nrql {
    query = "SELECT average(memoryUsedBytes) / average(memoryTotalBytes) * 100 FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' FACET hostname"
  }

  critical {
    operator              = "above"
    threshold             = 80
    threshold_duration    = 300
    threshold_occurrences = "all"
  }

  warning {
    operator              = "above"
    threshold             = 70
    threshold_duration    = 300
    threshold_occurrences = "all"
  }
}

# Alert Condition 3: Application Errors
resource "newrelic_alert_condition" "application_errors" {
  policy_id = newrelic_alert_policy.production.id
  type      = "apm_app_metric"
  name      = "Application Errors - ${title(var.environment)}"
  enabled   = true

  entities = ["${var.app_name}-${var.environment}"]

  metric = "error_rate"

  condition_scope = "application"

  term {
    duration      = 5
    operator      = "above"
    priority      = "critical"
    threshold     = 1
    time_function = "all"
  }
}

# Alert Condition 4: High Response Time
resource "newrelic_alert_condition" "high_response_time" {
  policy_id = newrelic_alert_policy.production.id
  type      = "apm_app_metric"
  name      = "High Response Time - ${title(var.environment)}"
  enabled   = true

  entities = ["${var.app_name}-${var.environment}"]

  metric = "apdex"

  condition_scope = "application"

  term {
    duration      = 5
    operator      = "below"
    priority      = "warning"
    threshold     = 0.7
    time_function = "all"
  }
}

# Alert Condition 5: JVM Heap Memory High
resource "newrelic_alert_condition" "jvm_heap_memory" {
  policy_id = newrelic_alert_policy.production.id
  type      = "apm_jvm_metric"
  name      = "JVM Heap Memory High - ${title(var.environment)}"
  enabled   = true

  entities = ["${var.app_name}-${var.environment}"]

  metric = "heap_memory_usage"

  condition_scope = "application"

  term {
    duration      = 5
    operator      = "above"
    priority      = "warning"
    threshold     = 85
    time_function = "all"
  }
}

# Link notification channels to policy (if using existing channels)
# To use this, first create notification channels in New Relic UI,
# then pass their IDs via the notification_channels variable
resource "newrelic_alert_policy_channel" "policy_channels" {
  count = length(var.notification_channels) > 0 ? length(var.notification_channels) : 0

  policy_id   = newrelic_alert_policy.production.id
  channel_ids = var.notification_channels
}

