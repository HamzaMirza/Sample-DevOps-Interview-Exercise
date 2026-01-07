provider "newrelic" {
  account_id = var.account_id
  api_key    = var.api_key
  region     = "US" # or "EU" for European accounts
}

