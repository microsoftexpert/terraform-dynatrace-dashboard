terraform {
 required_version = ">= 1.12.0"

 required_providers {
 dynatrace = {
 source = "dynatrace-oss/dynatrace"
 version = "~> 1.98"
 }
 }
}

# No `provider "dynatrace" {}` block here by design.
#
# Auth (OAuth client credentials, platform token, or legacy API token) and the environment URL
# (`dt_env_url`) are provider/caller concerns, never module variables — see this module's SCOPE.md
# "Required OAuth Scopes / API Token Permissions" section for the specific mechanisms
# `dynatrace_dashboard` accepts. The caller configures the `dynatrace`
# provider once, outside of this module.
