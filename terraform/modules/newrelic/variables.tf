variable "app_name" {
  description = "Application name"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "account_id" {
  description = "New Relic account ID"
  type        = number
  sensitive   = true
}

variable "api_key" {
  description = "New Relic API key (NerdGraph API key)"
  type        = string
  sensitive   = true
}

variable "notification_channels" {
  description = "List of notification channel IDs for alerts"
  type        = list(string)
  default     = []
}

