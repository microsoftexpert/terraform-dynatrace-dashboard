# End-to-end composition — terraform-dynatrace-dashboard -> terraform-dynatrace-dashboard-sharing
#
# Wires this module's `id` output into the sibling terraform-dynatrace-dashboard-sharing module's
# `dashboard_id` input, configuring who can view/edit the dashboard independently of its tile layout.
# See README.md "Example Library" item 15 and "Where this fits" for the full narrative.
#
# Both underlying resources (dynatrace_dashboard, dynatrace_dashboard_sharing) are legacy
# API-token-only (ReadConfig/WriteConfig) — a single correctly-scoped API token authenticates both
# resources in this composition; no OAuth client credential authenticates either.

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
 tags = ["payments", "production"]
 }

 tile = {
 runbook-header = {
 name = "Runbook"
 tile_type = "HOST" # see README.md "Example Library" caveat on tile_type's enforced enum
 configured = true
 markdown = "## Payments platform — production overview"
 bounds = {
 top = 0
 left = 0
 width = 684
 height = 76
 }
 }
 }
}

module "dashboard_sharing" {
 source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard-sharing.git?ref=v1.0.0"

 # Implicit reference -- never depends_on.
 dashboard_id = module.dashboard.id

 # terraform-dynatrace-dashboard-sharing defaults `enabled` to false (private) per its own
 # secure-by-default posture -- set explicitly to true to make this sharing grant active.
 enabled = true

 permissions = {
 payments-team = {
 id = "7c2e8f1a-6b3d-4a90-9e5c-1f8a2d4b6c90"
 level = "EDIT"
 type = "GROUP"
 }
 }
}

output "dashboard_id" {
 value = module.dashboard.id
}

output "dashboard_sharing_id" {
 value = module.dashboard_sharing.id
}
