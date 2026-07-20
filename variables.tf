########################################################################################
# Canonical enum lists — single source of truth for every closed value set documented in the
# `dynatrace_dashboard` provider schema (verified against
# C:\tmp\dynatrace_schema\resource_schemas\dynatrace_dashboard.json, provider v1.100.0, pinned
# here at ~> 1.98). Referenced by the `validation {}` blocks below so the full, untruncated
# legal-value list exists exactly once and is reused for both the `condition` and the
# `error_message` (via `join(...)`), matching the precedent established in
# terraform-dynatrace-management-zone and terraform-dynatrace-autotag's variables.tf.
########################################################################################

locals {
 # `tile.tile_type` — schema: "the type of the tile. Must be either `APPLICATION_WORLDMAP`,
 # `RESOURCES`, `THIRD_PARTY_MOST_ACTIVE`, `UEM_CONVERSIONS_PER_GOAL`, `PROCESS_GROUPS_ONE` or
 # `HOST`."
 valid_tile_types = [
 "APPLICATION_WORLDMAP",
 "RESOURCES",
 "THIRD_PARTY_MOST_ACTIVE",
 "UEM_CONVERSIONS_PER_GOAL",
 "PROCESS_GROUPS_ONE",
 "HOST",
 ]

 # `tile.visualization` — schema: "Possible values are: `COLUMN_CHART`, `FUNNEL`, `LINE_CHART`,
 # `PIE_CHART`, `SINGLE_VALUE`, `TABLE`".
 valid_tile_visualizations = [
 "COLUMN_CHART",
 "FUNNEL",
 "LINE_CHART",
 "PIE_CHART",
 "SINGLE_VALUE",
 "TABLE",
 ]

 # `tile.name_size` — schema: "Possible values are `small`, `medium` and `large`." (lower-case,
 # verified against the live schema — not the SCREAMING_SNAKE_CASE style used elsewhere).
 valid_tile_name_sizes = ["small", "medium", "large"]

 # `tile.filter_config.type` — schema: "The type of the filter. Possible values are..." (51
 # values — the entity-type family this filter_config's chart/table applies to).
 valid_filter_config_types = [
 "ALB",
 "APPLICATION",
 "APPLICATION_METHOD",
 "APPMON",
 "ASG",
 "AWS_CREDENTIALS",
 "AWS_CUSTOM_SERVICE",
 "AWS_LAMBDA_FUNCTION",
 "CLOUD_APPLICATION",
 "CLOUD_APPLICATION_INSTANCE",
 "CLOUD_APPLICATION_NAMESPACE",
 "CONTAINER_GROUP_INSTANCE",
 "CUSTOM_APPLICATION",
 "CUSTOM_DEVICES",
 "CUSTOM_SERVICES",
 "DATABASE",
 "DATABASE_KEY_REQUEST",
 "DCRUM_APPLICATION",
 "DCRUM_ENTITY",
 "DYNAMO_DB",
 "EBS",
 "EC2",
 "ELB",
 "ENVIRONMENT",
 "ESXI",
 "EXTERNAL_SYNTHETIC_TEST",
 "GLOBAL_BACKGROUND_ACTIVITY",
 "HOST",
 "IOT",
 "KUBERNETES_CLUSTER",
 "KUBERNETES_NODE",
 "MDA_SERVICE",
 "MIXED",
 "MOBILE_APPLICATION",
 "MONITORED_ENTITY",
 "NLB",
 "PG_BACKGROUND_ACTIVITY",
 "PROBLEM",
 "PROCESS_GROUP_INSTANCE",
 "RDS",
 "REMOTE_PLUGIN",
 "SERVICE",
 "SERVICE_KEY_REQUEST",
 "SYNTHETIC_BROWSER_MONITOR",
 "SYNTHETIC_HTTPCHECK",
 "SYNTHETIC_HTTPCHECK_STEP",
 "SYNTHETIC_LOCATION",
 "SYNTHETIC_TEST",
 "SYNTHETIC_TEST_STEP",
 "UI_ENTITY",
 "VIRTUAL_MACHINE",
 "WEB_CHECK",
 ]

 # `tile.filter_config.chart_config.{left,right}_axis_custom_unit` — schema: "Either one of..."
 # (58 values). Both axis-unit fields share this identical enum per the live schema.
 valid_chart_axis_units = [
 "Bit",
 "BitPerHour",
 "BitPerMinute",
 "BitPerSecond",
 "Byte",
 "BytePerHour",
 "BytePerMinute",
 "BytePerSecond",
 "Cores",
 "Count",
 "Day",
 "DecibelMilliWatt",
 "GibiByte",
 "Giga",
 "GigaByte",
 "Hour",
 "KibiByte",
 "KibiBytePerHour",
 "KibiBytePerMinute",
 "KibiBytePerSecond",
 "Kilo",
 "KiloByte",
 "KiloBytePerHour",
 "KiloBytePerMinute",
 "KiloBytePerSecond",
 "MebiByte",
 "MebiBytePerHour",
 "MebiBytePerMinute",
 "MebiBytePerSecond",
 "Mega",
 "MegaByte",
 "MegaBytePerHour",
 "MegaBytePerMinute",
 "MegaBytePerSecond",
 "MicroSecond",
 "MilliCores",
 "MilliSecond",
 "MilliSecondPerMinute",
 "Minute",
 "Month",
 "NanoSecond",
 "NanoSecondPerMinute",
 "NotApplicable",
 "PerHour",
 "PerMinute",
 "PerSecond",
 "Percent",
 "Pixel",
 "Promille",
 "Ratio",
 "Second",
 "State",
 "Unspecified",
 "Week",
 "Year",
 ]

 # `tile.filter_config.chart_config.series.type` — schema: "The visualization of the timeseries
 # chart. Possible values are `AREA`, `BAR` and `LINE`."
 valid_series_types = ["AREA", "BAR", "LINE"]

 # `dashboard_metadata.dynamic_filters.filters` — schema lists these fixed values plus a
 # `TAG_KEY:<tagname>` prefix pattern for arbitrary tag-key filters (not a fixed enum member —
 # validated separately below via `startswith(..., "TAG_KEY:")`).
 valid_dynamic_filter_values = [
 "OS_TYPE",
 "SERVICE_TYPE",
 "DEPLOYMENT_TYPE",
 "APPLICATION_INJECTION_TYPE",
 "PAAS_VENDOR_TYPE",
 "DATABASE_VENDOR",
 "HOST_VIRTUALIZATION_TYPE",
 "HOST_MONITORING_MODE",
 "KUBERNETES_CLUSTER",
 "RELATED_CLOUD_APPLICATION",
 "RELATED_NAMESPACE",
 ]
}

########################################################################################
# unknowns — root-level classic-Config-API-style passthrough.
########################################################################################

variable "unknowns" {
 type = string
 default = null

 description = <<-DESC
 Optional. `dynatrace_dashboard.unknowns` — schema: "allows for configuring properties that
 are not explicitly supported by the current version of this provider."

 ⚠️ This is a classic-Config-API-style escape hatch present even on this modern, HCL-typed
 resource — a real schema quirk, not an authoring oversight (see SCOPE.md "Provider gotchas").
 Its presence is the tell that some dashboard/tile/visualization configurations achievable in
 the Dynatrace UI may not be fully expressible via this module's typed `object()` schema. If
 you find yourself needing this field to express a real configuration, first consider whether
 the sibling `terraform-dynatrace-json-dashboard` module (which takes a raw JSON blob and fully
 covers whatever the UI can produce) is a better fit than fighting this module's typed
 contract with a raw passthrough string.

 Default: `null` (omitted — no passthrough properties configured).
 DESC
}

########################################################################################
# dashboard_metadata — single-instance wrapper (schema: nesting_mode "list", max_items 1).
# Modeled as a single optional nested object, not a for_each collection, per SCOPE.md.
#
# NOTE on deliberate scope exclusion: the live schema also documents a `shared` (bool) attribute
# and a `sharing_details { }` nested block on `dashboard_metadata`, but BOTH are marked
# `deprecated: true` by the provider itself with the identical deprecation message: "Please use
# the resource `dynatrace_dashboard_sharing` to configure share settings." Per this module's
# SCOPE.md ("Out of scope / consumed by id"), dashboard sharing has an independent lifecycle and
# is intentionally owned by the sibling `terraform-dynatrace-dashboard-sharing` module. This module
# therefore does NOT expose `shared` or `sharing_details` as variables — modeling a
# provider-deprecated pass-through field the provider itself tells you not to use anymore would
# both violate the "no invented/duplicated ownership" design decision in SCOPE.md and steer
# callers toward the exact anti-pattern the provider's own deprecation notice warns against.
########################################################################################

variable "dashboard_metadata" {
 type = object({
 # Required (whenever dashboard_metadata is set). `dashboard_metadata.name` — "the name of the
 # dashboard".
 name = string

 # Required (whenever dashboard_metadata is set). `dashboard_metadata.owner` — "the owner of
 # the dashboard".
 owner = string

 # Optional. `dashboard_metadata.consistent_colors` — "The tile uses consistent colors when
 # rendering its content". No documented default; omitting it (`null`) defers to the API's own
 # server-side behavior.
 consistent_colors = optional(bool)

 # Optional. `dashboard_metadata.preset` — "the dashboard is a preset (`true`) or not
 # (`false`). Default is `false`." Provider-documented default baked in below.
 preset = optional(bool, false)

 # Optional. `dashboard_metadata.tags` — "a set of tags assigned to the dashboard".
 tags = optional(set(string))

 # Optional. `dashboard_metadata.tiles_name_size` — schema documents no further description
 # ("No documentation available") beyond the attribute's existence; no enum values or default
 # are documented, so this is left as a plain optional string rather than an invented enum.
 tiles_name_size = optional(string)

 # Optional. `dashboard_metadata.unknowns` — same classic-Config-API-style passthrough quirk as
 # the resource root's `unknowns` (see the module-level `unknowns` variable's description).
 unknowns = optional(string)

 # Optional. `dashboard_metadata.valid_filter_keys` — "a set of all possible global dashboard
 # filters that can be applied to dashboard".
 valid_filter_keys = optional(set(string))

 # Optional. `dashboard_metadata.dynamic_filters` — schema: nesting_mode "list", max_items 1;
 # "Dashboard filter configuration of a dashboard". Modeled as a single nested optional object.
 dynamic_filters = optional(object({
 # Required (whenever dynamic_filters is set). `dynamic_filters.filters` — "A set of all
 # possible global dashboard filters that can be applied to a dashboard. Currently supported
 # values are: OS_TYPE, SERVICE_TYPE, DEPLOYMENT_TYPE, APPLICATION_INJECTION_TYPE,
 # PAAS_VENDOR_TYPE, DATABASE_VENDOR, HOST_VIRTUALIZATION_TYPE, HOST_MONITORING_MODE,
 # KUBERNETES_CLUSTER, RELATED_CLOUD_APPLICATION, RELATED_NAMESPACE, TAG_KEY:<tagname>."
 # Enforced by this variable's validation block below (fixed values plus a `TAG_KEY:` prefix
 # pattern for arbitrary tag keys — the type system alone cannot express the prefix case).
 filters = set(string)

 # Optional. `dynamic_filters.tag_suggestion_types` — "A set of entities applied for tag
 # filter suggestions... Only applicable if the **filters** set includes `TAG_KEY:<tagname>`."
 tag_suggestion_types = optional(set(string))

 # Optional. `dynamic_filters.unknowns` — same passthrough quirk.
 unknowns = optional(string)

 # Optional. `dynamic_filters.generic_tag_filters` — schema: nesting_mode "list", max_items
 # 1; "A set of generic tag filters that can be applied to a dashboard". This wrapper itself
 # carries no attributes of its own, only the repeatable `filter` block below.
 generic_tag_filters = optional(object({
 # Caller-keyed map, for_each convention, mirroring the schema's repeatable `filter`
 # block (nesting_mode "set", min_items 1 — the API requires at least one entry whenever
 # generic_tag_filters is rendered at all). main.tf renders the `generic_tag_filters`
 # wrapper only when this map is non-empty, so an empty map here means "no
 # generic_tag_filters block at all" rather than an invalid empty wrapper — the same
 # min_items-aware rendering pattern established in terraform-dynatrace-management-zone's
 # `rules` handling.
 filter = optional(map(object({
 # Required. `filter.entity_types` — "Entity types affected by tag".
 entity_types = set(string)

 # Optional. `filter.name` — "The display name used to identify this generic filter".
 name = optional(string)

 # Optional. `filter.suggestions_from_entity_type` — "The entity type for which the
 # suggestions should be provided."
 suggestions_from_entity_type = optional(string)

 # Optional. `filter.tag_key` — "The tag key for this filter".
 tag_key = optional(string)
 })), {})
 }))
 }))

 # Optional. `dashboard_metadata.filter` — schema: nesting_mode "list", max_items 1; "Global
 # filter Settings for the Dashboard". Modeled as a single nested optional object.
 filter = optional(object({
 # Optional. `filter.timeframe` — "the default timeframe of the dashboard". No enum
 # documented by the live schema; left as a plain string.
 timeframe = optional(string)

 # Optional. `filter.unknowns` — same passthrough quirk.
 unknowns = optional(string)

 # Optional. `filter.management_zone` — "the management zone this dashboard applies to".
 # The live schema's nested block for this has no `max_items` key at all, but the singular
 # wording ("the management zone", not "management zones") and every real-world dashboard
 # scoping only ever needs one active management-zone filter make a single nested optional
 # object the faithful modeling choice here — not a map(object({...})) collection. See this
 # module's SCOPE.md/report for this judgment call; re-verify against a future schema
 # revision if Dynatrace ever documents multiple simultaneous management-zone filters.
 management_zone = optional(object({
 # Required. `management_zone.id` — "the ID of the Dynatrace entity". Pass a management
 # zone ID (e.g. the `id` output of a `terraform-dynatrace-management-zone` instance) here —
 # this module does not manage management zones itself.
 id = string

 # Optional. `management_zone.description` — "a short description of the Dynatrace
 # entity".
 description = optional(string)

 # Optional. `management_zone.name` — "the name of the Dynatrace entity". Computed/
 # informational on read; settable but not required to reference the zone (the API
 # resolves by `id`).
 name = optional(string)

 # Optional. `management_zone.unknowns` — same passthrough quirk.
 unknowns = optional(string)
 }))
 }))
 })
 default = null

 description = <<-DESC
 Optional. Single-instance dashboard metadata block (`dashboard_metadata` on
 `dynatrace_dashboard.this` — schema: nesting_mode "list", max_items 1). Not a for_each
 collection; there is exactly one dashboard_metadata per dashboard.

 ℹ️ Whenever this is set, `name` and `owner` are both required by the live schema. When left
 `null` (the default), main.tf renders `dynatrace_dashboard.this` with no `dashboard_metadata`
 block at all — this is technically legal to `plan`/`validate` per the Terraform schema (the
 block is optional at the root), but a dashboard with no name/owner is very unlikely to be a
 meaningful, apply-able Dynatrace dashboard in practice; verify against your environment before
 relying on an omitted dashboard_metadata for anything beyond a schema/wiring smoke test.

 🔒 SCOPE NOTE: sharing configuration (`shared`, `sharing_details`) is intentionally NOT part of
 this object — both are provider-deprecated in favor of the `dynatrace_dashboard_sharing`
 resource, owned by the sibling `terraform-dynatrace-dashboard-sharing` module (consumes this
 module's `id` output as `dashboard_id`). See SCOPE.md "Out of scope / consumed by id".

 Shape:
 ```
 {
 name = string # required
 owner = string # required
 consistent_colors = optional(bool)
 preset = optional(bool, false)
 tags = optional(set(string))
 tiles_name_size = optional(string)
 unknowns = optional(string) # escape hatch — see the module-level `unknowns` note
 valid_filter_keys = optional(set(string))

 dynamic_filters = optional({
 filters = set(string) # required; enum ∪ "TAG_KEY:<tagname>" prefix
 tag_suggestion_types = optional(set(string))
 unknowns = optional(string)
 generic_tag_filters = optional({
 filter = optional(map({ # caller-keyed; >=1 entry required if rendered
 entity_types = set(string) # required
 name = optional(string)
 suggestions_from_entity_type = optional(string)
 tag_key = optional(string)
 }), {})
 })
 })

 filter = optional({
 timeframe = optional(string)
 unknowns = optional(string)
 management_zone = optional({
 id = string # required — pass a management-zone module's `id` output
 description = optional(string)
 name = optional(string)
 unknowns = optional(string)
 })
 })
 }
 ```

 Default: `null` (no dashboard_metadata block rendered at all).
 DESC

 validation {
 condition = (var.dashboard_metadata == null ? true: (var.dashboard_metadata.dynamic_filters == null ? true: alltrue([
 for f in var.dashboard_metadata.dynamic_filters.filters:
 contains(local.valid_dynamic_filter_values, f) || startswith(f, "TAG_KEY:")
 ])))
 error_message = "var.dashboard_metadata.dynamic_filters.filters entries must each be one of: ${join(", ", local.valid_dynamic_filter_values)}, or a \"TAG_KEY:<tagname>\"-prefixed value."
 }
}

########################################################################################
# tile — genuinely repeatable, unbounded nested block_type (schema: nesting_mode "list", no
# max_items). Modeled as a caller-keyed map(object({...})), rendered via a single `dynamic "tile"`
# block with its own four nested dynamic sub-blocks (bounds, filter, filter_config,
# visualization_config), per SCOPE.md's "don't flatten deeply
# nested blocks" rule. Every real field below was read directly from
# C:\tmp\dynatrace_schema\resource_schemas\dynatrace_dashboard.json — do not trust this comment
# block alone if the provider pin is ever bumped; re-verify.
########################################################################################

variable "tile" {
 type = map(object({
 # Required. `tile.name` — "the name of the tile".
 name = string

 # Required. `tile.tile_type` — closed enum, see valid_tile_types.
 tile_type = string

 # Optional. `tile.assigned_entities` — "The list of Dynatrace entities, assigned to the
 # tile".
 assigned_entities = optional(list(string))

 # Optional. `tile.auto_refresh_disabled` — "Auto Refresh is disabled (`true`)".
 auto_refresh_disabled = optional(bool)

 # Optional. `tile.chart_visible` — schema documents no further description beyond the
 # attribute's existence; no default documented.
 chart_visible = optional(bool)

 # Optional. `tile.configured` — "The tile is configured and ready to use (`true`) or just
 # placed on the dashboard (`false`)".
 configured = optional(bool)

 # Optional. `tile.custom_name` — "The name of the tile, set by user".
 custom_name = optional(string)

 # Optional. `tile.exclude_maintenance_windows` — "Include (`false`) or exclude (`true`)
 # maintenance windows from availability calculations".
 exclude_maintenance_windows = optional(bool)

 # Optional. `tile.limit` — "The limit of the results, if not set will use the default value
 # of the system". Provider-side default is system-determined, not restated numerically by the
 # schema; leaving this `null` defers to that server-side default.
 limit = optional(number)

 # Optional. `tile.markdown` — "The markdown-formatted content of the tile". Relevant for
 # markdown-type tiles.
 markdown = optional(string)

 # Optional. `tile.metric` — "The metric assigned to the tile". A Dynatrace metric selector
 # string, not an cross-module ID reference (see SCOPE.md "Consumes").
 metric = optional(string)

 # Optional. `tile.name_size` — closed enum, see valid_tile_name_sizes.
 name_size = optional(string)

 # Optional. `tile.query` — "A user session query executed by the tile" (USQL).
 query = optional(string)

 # Optional. `tile.time_frame_shift` — "The comparison timeframe of the query. If specified,
 # you additionally get the results of the same query with the specified time shift".
 time_frame_shift = optional(string)

 # Optional. `tile.type` — "The attribute `type` exists for backwards compatibility. Usage is
 # discouraged. You should use `visualization` instead." Exposed here because the live schema
 # still accepts it, but callers should prefer `visualization` below; this module does not
 # invent or infer a value when omitted.
 type = optional(string)

 # Optional. `tile.unknowns` — same classic-Config-API-style passthrough quirk as the resource
 # root; see the module-level `unknowns` variable's description.
 unknowns = optional(string)

 # Optional. `tile.visualization` — closed enum, see valid_tile_visualizations.
 visualization = optional(string)

 # Optional. `tile.bounds` — schema: nesting_mode "list", max_items 1; "the position and size
 # of a tile". All four position/size fields are required whenever bounds is set.
 bounds = optional(object({
 height = number # required — "the height of the tile, in pixels"
 left = number # required — "the horizontal distance from the top left corner of the dashboard to the top left corner of the tile, in pixels"
 top = number # required — "the vertical distance from the top left corner of the dashboard to the top left corner of the tile, in pixels"
 width = number # required — "the width of the tile, in pixels"
 unknowns = optional(string)
 }))

 # Optional. `tile.filter` — schema: nesting_mode "list", max_items 1; "filter applied to a
 # tile. It overrides dashboard's filter".
 filter = optional(object({
 timeframe = optional(string) # "the default timeframe of the tile"
 unknowns = optional(string)

 # Optional. `filter.management_zone` — "the management zone this tile applies to". Same
 # singular-object modeling judgment call as dashboard_metadata.filter.management_zone above
 # (schema's nested block has no `max_items`, but the concept is singular per tile).
 management_zone = optional(object({
 id = string # required — a management-zone module's `id` output
 description = optional(string)
 name = optional(string)
 unknowns = optional(string)
 }))
 }))

 # Optional. `tile.filter_config` — schema: nesting_mode "list", max_items 1; the tile's
 # underlying chart/table data configuration. `custom_name`, `default_name`, and `type` are all
 # required whenever this block is set.
 filter_config = optional(object({
 custom_name = string # required — "The name of the tile, set by user"
 default_name = string # required — "The default name of the tile"
 type = string # required — closed enum, see valid_filter_config_types
 unknowns = optional(string)

 # Optional. `filter_config.chart_config` — schema: nesting_mode "list", max_items 1;
 # "Configuration of a custom chart". `type` is required whenever this block is set; the live
 # schema documents no closed enum for this specific `type` field (only "The type of the
 # chart", no possible-values list) — left as a plain string rather than an invented enum,
 # per house style (never invent an enum the schema doesn't document).
 chart_config = optional(object({
 type = string # required — no documented enum; see note above

 # Optional. `chart_config.axis_limits` — "The optional custom y-axis limits".
 axis_limits = optional(map(number))

 # Optional. `chart_config.left_axis_custom_unit` / `right_axis_custom_unit` — closed
 # enum, see valid_chart_axis_units (shared by both fields).
 left_axis_custom_unit = optional(string)
 right_axis_custom_unit = optional(string)

 # Optional. `chart_config.legend` — "Defines if a legend should be shown".
 legend = optional(bool)

 unknowns = optional(string)

 # Optional, caller-keyed map. `chart_config.result_metadata` — schema: nesting_mode
 # "list", no max_items; "Additional information about charted metric". This wrapper block
 # carries no attributes of its own, only the repeatable `config` block below. In practice
 # a chart typically renders a single result_metadata entry containing one `config` per
 # charted series, but the live schema does not cap either level, so both are modeled as
 # caller-keyed maps per for_each convention.
 result_metadata = optional(map(object({
 # Optional, caller-keyed map. `config` — schema: nesting_mode "list", no max_items;
 # "Additional metadata for charted metric".
 config = optional(map(object({
 custom_color = optional(string) # "The color of the metric in the chart, hex format"
 key = optional(string) # "A generated key by the Dynatrace Server" — usually server-computed; settable per schema
 last_modified = optional(number) # "The timestamp of the last metadata modification, in UTC milliseconds"
 unknowns = optional(string)
 })), {})
 })), {})

 # Optional, caller-keyed map. `chart_config.series` — schema: nesting_mode "list", no
 # max_items; "A list of charted metrics". Genuinely repeatable — a chart commonly charts
 # more than one metric series.
 series = optional(map(object({
 aggregation = string # required — "The charted aggregation of the metric"
 aggregation_rate = optional(string)
 entity_type = string # required — "The visualization of the timeseries chart" (schema description as documented; entity_type per attribute name)
 metric = string # required — "The name of the charted metric"

 # Optional. `series.percentile` — "The charted percentile. Only applicable if the
 # **aggregation** is set to `PERCENTILE`".
 percentile = optional(number)

 sort_ascending = optional(bool) # "Sort ascending (`true`) or descending (`false`)"
 sort_column = optional(bool) # "Sort the column (`true`) or (`false`)"
 type = string # required — closed enum, see valid_series_types
 unknowns = optional(string)

 # Optional, caller-keyed map. `series.dimension` — schema: nesting_mode "list", no
 # max_items; "Configuration of the charted metric splitting".
 dimension = optional(map(object({
 entity_dimension = optional(bool)
 id = string # required — "The ID of the dimension by which the metric is split"
 name = optional(string)
 unknowns = optional(string)
 values = optional(set(string)) # "The splitting value"
 })), {})
 })), {})
 }))

 # Optional. `filter_config.filters` — schema: nesting_mode "list", max_items 1;
 # "Configuration of a custom chart" (schema's literal description text, duplicated
 # verbatim across several nested blocks in this resource — read as authoritative regardless
 # of the copy-paste-looking repetition). Carries no attributes of its own, only the
 # repeatable `filter` block below.
 filters = optional(object({
 # Optional, caller-keyed map. `filters.filter` — schema: nesting_mode "list", no
 # max_items; "the tiles this Dashboard consist of" (schema's literal description text).
 filter = optional(map(object({
 entity_type = string # required — "The entity type (e.g. HOST, SERVICE,...)"

 # Optional, caller-keyed map. `filter.match` — schema: nesting_mode "list", no
 # max_items; "the tiles this Dashboard consist of" (schema's literal description text).
 match = optional(map(object({
 key = string # required — "The entity type (e.g. HOST, SERVICE,...)" (schema's literal description text on this field)
 values = optional(set(string)) # "the tiles this Dashboard consist of"
 })), {})
 })), {})
 }))
 }))

 # Optional. `tile.visualization_config` — schema: nesting_mode "list", max_items 1;
 # "Configuration of a User session query visualization tile".
 visualization_config = optional(object({
 has_axis_bucketing = optional(bool) # "The axis bucketing when enabled groups similar series in the same virtual axis"
 unknowns = optional(string)
 }))
 }))
 default = {}

 description = <<-DESC
 Optional. Caller-keyed map of dashboard tiles — map key is a caller-chosen stable identifier
 (e.g. `"prod-hosts-cpu"`), map value is one `tile { }` block per the live `dynatrace_dashboard`
 schema (nesting_mode "list", no `max_items` — genuinely repeatable and unbounded). Rendered via
 a single `dynamic "tile"` block in main.tf with nested dynamic blocks for each of `bounds`,
 `filter`, `filter_config`, and `visualization_config`.

 🔒 SECURE BY DEFAULT: defaults to `{}` (no tiles). An empty call to this module produces a
 `dynatrace_dashboard` resource with zero `tile` blocks — a syntactically valid, empty
 dashboard shell, not an error. This is the intentional secure-by-default posture: the empty
 call must produce the safe, inert resource, and callers must explicitly
 add tile entries to populate the dashboard.

 ℹ️ Some tile/visualization configurations achievable in the Dynatrace UI may not be fully
 expressible via this typed schema — the `unknowns` passthrough field present at nearly every
 level of `tile` is the tell (see the module-level `unknowns` variable's description). If a
 specific tile you need cannot be expressed here, consider the sibling
 `terraform-dynatrace-json-dashboard` module (raw JSON blob, full UI parity) instead of fighting
 this module's typed contract.

 Full per-tile shape (abbreviated — see the `type` constraint above for the authoritative,
 fully-commented schema):
 ```
 {
 name = string # required
 tile_type = string # required; enum — see valid_tile_types
 visualization = optional(string) # enum — see valid_tile_visualizations
 name_size = optional(string) # enum: small | medium | large
 #...14 more flat optional attributes (see the type constraint above)...

 bounds = optional({ height = number, left = number, top = number, width = number, unknowns = optional(string) })

 filter = optional({
 timeframe = optional(string)
 management_zone = optional({ id = string, description = optional(string), name = optional(string), unknowns = optional(string) })
 })

 filter_config = optional({
 custom_name = string # required
 default_name = string # required
 type = string # required; enum — see valid_filter_config_types (51 values)
 chart_config = optional({
 type = string # required; no documented enum
 left_axis_custom_unit = optional(string) # enum — see valid_chart_axis_units
 right_axis_custom_unit = optional(string) # enum — see valid_chart_axis_units
 result_metadata = optional(map({ config = optional(map({ custom_color = optional(string), key = optional(string), last_modified = optional(number) }), {}) }), {})
 series = optional(map({
 aggregation = string, entity_type = string, metric = string, type = string # enum: AREA | BAR | LINE
 dimension = optional(map({ id = string, name = optional(string), values = optional(set(string)) }), {})
 }), {})
 })
 filters = optional({
 filter = optional(map({
 entity_type = string
 match = optional(map({ key = string, values = optional(set(string)) }), {})
 }), {})
 })
 })

 visualization_config = optional({ has_axis_bucketing = optional(bool) })
 }
 ```

 Default: `{}` (empty dashboard shell — no tiles).
 DESC

 validation {
 condition = alltrue([for k, t in var.tile: contains(local.valid_tile_types, t.tile_type)])
 error_message = "Each entry in var.tile must have `tile_type` set to one of: ${join(", ", local.valid_tile_types)}."
 }

 validation {
 condition = alltrue([
 for k, t in var.tile:
 t.visualization == null ? true: contains(local.valid_tile_visualizations, t.visualization)
 ])
 error_message = "Each entry in var.tile, when `visualization` is set, must use one of: ${join(", ", local.valid_tile_visualizations)}."
 }

 validation {
 condition = alltrue([
 for k, t in var.tile:
 t.name_size == null ? true: contains(local.valid_tile_name_sizes, t.name_size)
 ])
 error_message = "Each entry in var.tile, when `name_size` is set, must use one of: ${join(", ", local.valid_tile_name_sizes)}."
 }

 validation {
 condition = alltrue([
 for k, t in var.tile:
 t.filter_config == null ? true: contains(local.valid_filter_config_types, t.filter_config.type)
 ])
 error_message = "Each entry in var.tile, when `filter_config` is set, must have `filter_config.type` set to one of: ${join(", ", local.valid_filter_config_types)}."
 }

 validation {
 condition = alltrue(flatten([
 for k, t in var.tile: (t.filter_config == null ? [true]: (t.filter_config.chart_config == null ? [true]: [
 t.filter_config.chart_config.left_axis_custom_unit == null ? true: contains(local.valid_chart_axis_units, t.filter_config.chart_config.left_axis_custom_unit),
 t.filter_config.chart_config.right_axis_custom_unit == null ? true: contains(local.valid_chart_axis_units, t.filter_config.chart_config.right_axis_custom_unit),
 ]))
 ]))
 error_message = "Each entry in var.tile, when `filter_config.chart_config.left_axis_custom_unit` or `right_axis_custom_unit` is set, must use one of: ${join(", ", local.valid_chart_axis_units)}."
 }

 validation {
 condition = alltrue(flatten([
 for k, t in var.tile: [
 for sk, s in(t.filter_config == null ? {}: (t.filter_config.chart_config == null ? {}: t.filter_config.chart_config.series)): contains(local.valid_series_types, s.type)
 ]
 ]))
 error_message = "Each entry in var.tile's filter_config.chart_config.series must have `type` set to one of: ${join(", ", local.valid_series_types)}."
 }
}
