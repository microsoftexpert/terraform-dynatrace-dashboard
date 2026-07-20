# Quick Start — terraform-dynatrace-dashboard
#
# Smallest real call: a named, owned dashboard with no tiles yet (an inert shell). See the module's
# README.md "Example Library" for tile-populated variants.
#
# The caller configures the `dynatrace` provider (a legacy API token with ReadConfig/WriteConfig — this
# resource is API-token-only, see README.md "Required OAuth Scopes / API Token Permissions") outside
# this example, e.g. via environment variables:
# DYNATRACE_API_TOKEN, DT_ENV_URL (or dt_env_url provider argument)

terraform {
 required_version = ">= 1.12.0"

 required_providers {
 dynatrace = {
 source = "dynatrace-oss/dynatrace"
 version = "~> 1.98"
 }
 }
}

module "dashboard" {
 source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

 dashboard_metadata = {
 name = "Payments — Production Overview"
 owner = "platform-engineering"
 }
}

output "dashboard_id" {
 value = module.dashboard.id
}
