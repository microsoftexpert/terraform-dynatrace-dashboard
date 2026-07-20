# SCOPE.md — terraform-dynatrace-dashboard

## Design intent
Owns a Dynatrace dashboard as a single composite unit: the dashboard's metadata (name, owner, sharing
preset, tags) and its caller-keyed collection of tiles (charts, markdown, metrics, etc.). This is the
modern, HCL-typed dashboard resource — distinct from `dynatrace_json_dashboard` (a classic Config-API
resource that takes a raw JSON blob instead of typed tile blocks, covered by the sibling
`terraform-dynatrace-json-dashboard` module).

## In scope
- `dynatrace_dashboard.this` (single instance)
- `dashboard_metadata` — a single-instance, `max_items: 1` nested block (not a separate resource);
  modeled as a single nested `object()` attribute, not a for_each collection.
- `tile` — a genuinely repeatable, unbounded nested `block_type` (confirmed via the live schema,
  `dynatrace-oss/dynatrace` v1.100.0: `nesting_mode: "list"`, no `max_items`); modeled as a caller-keyed
  `map(object({...}))` variable rendered via a `dynamic "tile"` block, per this session's established
  pattern for provider-nested (not separately-resourced) repeatable collections. Each `tile` has four of
  its own nested sub-blocks (`bounds`, `filter`, `filter_config`, `visualization_config`) — mirror their
  full depth per the "don't flatten deeply nested blocks" rule; confirm every
  field against the live schema during initial authoring, this SCOPE.md does not attempt
  to enumerate them all.
- `metadata` — verified against the live schema: schema-technically `Optional` (not `Read-Only`), but
  the provider marks the whole block `Deprecated` with the note *"exists for backwards compatibility but
  shouldn't get specified anymore."* Its three fields (`cluster_version`, `configuration_versions`,
  `current_configuration_versions`) read as provider-managed interop/versioning fields a caller has no
  legitimate reason to set. This module does not expose `metadata` as a caller input — same "don't model
  a field the provider itself tells you not to use" reasoning already applied to
  `shared`/`sharing_details` below, not because Terraform enforces it as read-only.

## Out of scope / consumed by id
- Dashboard sharing configuration (`dynatrace_dashboard_sharing`) is owned by the sibling
  `terraform-dynatrace-dashboard-sharing` module, which consumes this module's `id` as `dashboard_id` —
  intentionally kept separate since a dashboard's sharing configuration has an independent lifecycle
  (commonly toggled without touching the dashboard's tile layout).

## Consumes
| Input | Type | Source module |
|---|---|---|
| *(none)* | | This module has no required cross-module inputs; `tile` entries may optionally reference metric/entity identifiers the caller supplies directly (not typed as Casey's cross-module references, since tile-level metric selectors are Dynatrace query strings, not resource IDs). |

## 🔑 Required OAuth Scopes / API Token Permissions
- **VERIFIED** directly against the live provider schema for `dynatrace_dashboard`
  (`dynatrace-oss/dynatrace` v1.100.0, provider registry doc id 12716989). The resource's own
  documentation states, verbatim: *"This resource requires the API token scopes **Read configuration**
  (`ReadConfig`) and **Write configuration** (`WriteConfig`)."* No OAuth client-credential scope, no
  platform-token equivalent, and no Settings 2.0 scope (`settings:objects:read`/`write` or
  `settings.read`/`settings.write`) is documented anywhere on this resource's page.
- **This resource is legacy-API-token-only.** `dynatrace_dashboard` is a classic Config API resource,
  not a Settings 2.0 resource — the `unknowns` passthrough present at nearly every nesting level (root,
  `dashboard_metadata`, `tile`, and every `tile` sub-block) is the schema-level tell for this, and the
  auth documentation confirms it. Do **not** attempt to authenticate against this resource with OAuth
  client credentials or a platform token alone; provision a legacy API token with `ReadConfig` and
  `WriteConfig`.
- **Provider-level deprecation notice (documentation, not schema-enforced):** the provider's own docs
  page for this resource carries `subcategory: "Deprecated"` and an explicit callout: *"This resource
  frequently falls behind due to the constant additions/changes to the dashboard schema, instead it is
  recommended to use `dynatrace_json_dashboard` which allows to send the full JSON payload."* This is a
  documentation-level steer from the provider maintainers, not a Terraform `deprecated` schema attribute
  on the resource itself (the resource is not scheduled for removal and continues to plan/apply
  normally) — but it is a material fact for module consumers choosing between this module and
  `terraform-dynatrace-json-dashboard`, and must be surfaced prominently in this module's README, not
  buried.

## Dynatrace Prerequisites
- A legacy Dynatrace API token provisioned with the `ReadConfig` and `WriteConfig` token permissions
  (see above — this is the only auth mechanism this resource accepts; an OAuth-only or
  platform-token-only provider configuration cannot authenticate this resource).
- No ActiveGate, ingest-source, or synthetic-location prerequisites apply to this resource.

## Emits
| Output | Description | Consumed by |
|---|---|---|
| `id` | Dashboard ID | `terraform-dynatrace-dashboard-sharing` (as `dashboard_id`); reference for any tile/document hyperlink needing this dashboard's ID |
| `tile_keys` | The caller-chosen keys of the configured `tile` map | Reference only; tiles have no independent identity of their own |

## Provider gotchas
- The provider's own docs page for `dynatrace_dashboard` is filed under `subcategory: "Deprecated"` and
  opens with a callout recommending `dynatrace_json_dashboard` instead, because this typed schema
  "frequently falls behind" the Dynatrace UI's actual dashboard capabilities. The resource itself is
  fully functional and not scheduled for removal — this is a documentation-level steer, not a
  Terraform-enforced deprecation — but it must be surfaced to callers up front, not buried.
- This resource is **legacy API-token-only** (`ReadConfig`/`WriteConfig`) — no OAuth or platform-token
  path is documented for it. See "Required OAuth Scopes / API Token Permissions" above.
- `dashboard_metadata` and the resource root both carry an `unknowns` passthrough attribute — a
  classic-Config-API-style escape hatch for schema fields the provider hasn't (yet) typed. Document this
  explicitly: some tile/visualization configurations achievable in the Dynatrace UI may not be fully
  expressible via this module's typed schema, and a caller needing those specific configurations should
  consider `terraform-dynatrace-json-dashboard` instead.
- `tile` has no separate child resource — there is nothing to reference via `<keystone>.this.id` for an
  individual tile.
- Verify current force-new/immutable fields against the live schema during initial authoring — the
  Discovery pass for this module confirmed only the top-level attribute/block_type shape, not per-field
  mutability, given the resource's size (~40KB of raw schema).

## Design decisions
- Tiles stay modeled as an owned, caller-keyed `map(object({...}))` (not a `list`), matching every other
  nested-repeatable-collection module authored this session, for uniform for_each ergonomics.
- An empty call (no tiles) should still produce a valid, empty dashboard — confirm and document this
  during initial authoring rather than assuming.
