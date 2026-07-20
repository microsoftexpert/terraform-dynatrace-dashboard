output "id" {
 description = "The Dynatrace-assigned ID of the dashboard. Pass this to the sibling terraform-dynatrace-dashboard-sharing module as `dashboard_id`, or as a reference for any tile/document hyperlink needing this dashboard's ID — never hardcode a dashboard ID."
 value = dynatrace_dashboard.this.id
}

output "tile_keys" {
 description = "The caller-chosen keys of the configured var.tile map (the Terraform-side for_each key set, not a provider-assigned ID — tiles are a nested block_type inside dynatrace_dashboard.this with no independent identity of their own)."
 value = keys(var.tile)
}
