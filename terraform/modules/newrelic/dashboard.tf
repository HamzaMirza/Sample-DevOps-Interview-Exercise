resource "newrelic_one_dashboard" "application_overview" {
  name        = "${var.app_name} ${title(var.environment)} - Application Overview"
  description = "Comprehensive dashboard for ${var.app_name} ${var.environment} application monitoring"
  permissions = "PUBLIC_READ_WRITE"

  # Page 1: Application Performance
  page {
    name = "Application Performance"

    widget_line {
      title  = "Average Response Time"
      row    = 1
      column = 1
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT average(duration) FROM Transaction WHERE appName = '${var.app_name}-${var.environment}' TIMESERIES"
      }
    }

    widget_area {
      title  = "Error Rate"
      row    = 1
      column = 5
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT count(*) FROM TransactionError WHERE appName = '${var.app_name}-${var.environment}' TIMESERIES"
      }
    }

    widget_bar {
      title  = "Throughput (Requests per Minute)"
      row    = 4
      column = 1
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT count(*) FROM Transaction WHERE appName = '${var.app_name}-${var.environment}' TIMESERIES"
      }
    }

    widget_billboard {
      title  = "Apdex Score"
      row    = 4
      column = 5
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT average(apdex) FROM Metric WHERE appName = '${var.app_name}-${var.environment}'"
      }
    }

    widget_table {
      title  = "Top Transactions by Duration"
      row    = 7
      column = 1
      width  = 8
      height = 4

      nrql_query {
        query = "SELECT average(duration) FROM Transaction WHERE appName = '${var.app_name}-${var.environment}' FACET name LIMIT 10"
      }
    }
  }

  # Page 2: Infrastructure
  page {
    name = "Infrastructure"

    widget_line {
      title  = "CPU Utilization by Host"
      row    = 1
      column = 1
      width  = 6
      height = 3

      nrql_query {
        query = "SELECT average(cpuPercent) FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' TIMESERIES FACET hostname"
      }
    }

    widget_area {
      title  = "Memory Utilization %"
      row    = 1
      column = 7
      width  = 6
      height = 3

      nrql_query {
        query = "SELECT average(memoryUsedBytes) / average(memoryTotalBytes) * 100 FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' TIMESERIES FACET hostname"
      }
    }

    widget_line {
      title  = "JVM Heap Usage %"
      row    = 4
      column = 1
      width  = 6
      height = 3

      nrql_query {
        query = "SELECT average(jvm.heap.used) / average(jvm.heap.max) * 100 FROM Metric WHERE appName = '${var.app_name}-${var.environment}' TIMESERIES"
      }
    }

    widget_line {
      title  = "Network I/O"
      row    = 4
      column = 7
      width  = 6
      height = 3

      nrql_query {
        query = "SELECT average(networkRxBytes), average(networkTxBytes) FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' TIMESERIES"
      }
    }

    widget_billboard {
      title  = "ECS Task Count"
      row    = 7
      column = 1
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT count(*) FROM SystemSample WHERE environment = '${var.environment}' AND service = '${var.app_name}' FACET hostname"
      }
    }
  }

  # Page 3: Errors & Exceptions
  page {
    name = "Errors & Exceptions"

    widget_pie {
      title  = "Errors by Type"
      row    = 1
      column = 1
      width  = 6
      height = 4

      nrql_query {
        query = "SELECT count(*) FROM TransactionError WHERE appName = '${var.app_name}-${var.environment}' FACET error.class LIMIT 10"
      }
    }

    widget_area {
      title  = "Error Rate Over Time"
      row    = 1
      column = 7
      width  = 6
      height = 4

      nrql_query {
        query = "SELECT count(*) FROM TransactionError WHERE appName = '${var.app_name}-${var.environment}' TIMESERIES FACET error.class"
      }
    }

    widget_table {
      title  = "Top Error Messages"
      row    = 5
      column = 1
      width  = 12
      height = 4

      nrql_query {
        query = "SELECT count(*) FROM TransactionError WHERE appName = '${var.app_name}-${var.environment}' FACET error.message LIMIT 10"
      }
    }
  }

  # Page 4: Custom Metrics
  page {
    name = "Custom Metrics"

    widget_line {
      title  = "Custom Metrics Overview"
      row    = 1
      column = 1
      width  = 12
      height = 4

      nrql_query {
        query = "SELECT * FROM Metric WHERE metricName LIKE 'Custom/%' AND appName = '${var.app_name}-${var.environment}' TIMESERIES"
      }
    }

    widget_billboard {
      title  = "Health Check Status"
      row    = 5
      column = 1
      width  = 4
      height = 3

      nrql_query {
        query = "SELECT average(Custom/HealthCheck/Status) FROM Metric WHERE appName = '${var.app_name}-${var.environment}'"
      }
    }
  }
}

