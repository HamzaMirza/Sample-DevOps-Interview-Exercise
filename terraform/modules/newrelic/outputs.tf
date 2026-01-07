output "dashboard_id" {
  description = "New Relic dashboard ID"
  value       = newrelic_one_dashboard.application_overview.id
}

output "dashboard_url" {
  description = "New Relic dashboard URL"
  value       = "https://one.newrelic.com/nerdgraph?query=${urlencode("{\"query\":\"{actor {entity(guid: \\\"${newrelic_one_dashboard.application_overview.guid}\\\") {name}}}\"}")}"
}

output "alert_policy_id" {
  description = "New Relic alert policy ID"
  value       = newrelic_alert_policy.production.id
}

output "alert_policy_name" {
  description = "New Relic alert policy name"
  value       = newrelic_alert_policy.production.name
}

