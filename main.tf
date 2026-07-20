# Thin, total renderer for the dashboard keystone. No separate owned child resource exists for
# `tile` — the live schema for `dynatrace_dashboard` (v1.100.0, confirmed via
# `terraform providers schema -json`) exposes `tile` as a repeatable block_type nested directly
# inside this single resource (nesting_mode "list", no max_items), not as an independent resource.
# See SCOPE.md "Provider gotchas" for the full detail, including the `unknowns` passthrough quirk
# present at nearly every nesting level of this resource.

resource "dynatrace_dashboard" "this" {
 unknowns = try(var.unknowns, null)

 # dashboard_metadata — single-instance wrapper (max_items 1). Rendered only when the caller
 # supplies it; an empty call (var.dashboard_metadata = null) omits this block entirely.
 dynamic "dashboard_metadata" {
 for_each = var.dashboard_metadata != null ? [var.dashboard_metadata]: []

 content {
 name = dashboard_metadata.value.name
 owner = dashboard_metadata.value.owner
 consistent_colors = try(dashboard_metadata.value.consistent_colors, null)
 preset = try(dashboard_metadata.value.preset, null)
 tags = try(dashboard_metadata.value.tags, null)
 tiles_name_size = try(dashboard_metadata.value.tiles_name_size, null)
 unknowns = try(dashboard_metadata.value.unknowns, null)
 valid_filter_keys = try(dashboard_metadata.value.valid_filter_keys, null)

 dynamic "dynamic_filters" {
 for_each = dashboard_metadata.value.dynamic_filters != null ? [dashboard_metadata.value.dynamic_filters]: []

 content {
 filters = dynamic_filters.value.filters
 tag_suggestion_types = try(dynamic_filters.value.tag_suggestion_types, null)
 unknowns = try(dynamic_filters.value.unknowns, null)

 # generic_tag_filters requires at least one `filter` entry per the live schema
 # (min_items:1 on `filter`) whenever it is rendered at all — only render the wrapper
 # when the caller-keyed filter map is actually non-empty, mirroring the min_items-aware
 # rendering pattern established in terraform-dynatrace-management-zone's `rules` handling.
 dynamic "generic_tag_filters" {
 for_each = (dynamic_filters.value.generic_tag_filters != null &&
 length(try(dynamic_filters.value.generic_tag_filters.filter, {})) > 0) ? [dynamic_filters.value.generic_tag_filters]: []

 content {
 dynamic "filter" {
 for_each = generic_tag_filters.value.filter

 content {
 entity_types = filter.value.entity_types
 name = try(filter.value.name, null)
 suggestions_from_entity_type = try(filter.value.suggestions_from_entity_type, null)
 tag_key = try(filter.value.tag_key, null)
 }
 }
 }
 }
 }
 }

 dynamic "filter" {
 for_each = dashboard_metadata.value.filter != null ? [dashboard_metadata.value.filter]: []

 content {
 timeframe = try(filter.value.timeframe, null)
 unknowns = try(filter.value.unknowns, null)

 dynamic "management_zone" {
 for_each = filter.value.management_zone != null ? [filter.value.management_zone]: []

 content {
 id = management_zone.value.id
 description = try(management_zone.value.description, null)
 name = try(management_zone.value.name, null)
 unknowns = try(management_zone.value.unknowns, null)
 }
 }
 }
 }
 }
 }

 # tile — genuinely repeatable, unbounded (no max_items). Caller-keyed map(object) rendered here
 # via a single `dynamic "tile"` block with four of its own nested dynamic sub-blocks.
 dynamic "tile" {
 for_each = var.tile

 content {
 name = tile.value.name
 tile_type = tile.value.tile_type
 assigned_entities = try(tile.value.assigned_entities, null)
 auto_refresh_disabled = try(tile.value.auto_refresh_disabled, null)
 chart_visible = try(tile.value.chart_visible, null)
 configured = try(tile.value.configured, null)
 custom_name = try(tile.value.custom_name, null)
 exclude_maintenance_windows = try(tile.value.exclude_maintenance_windows, null)
 limit = try(tile.value.limit, null)
 markdown = try(tile.value.markdown, null)
 metric = try(tile.value.metric, null)
 name_size = try(tile.value.name_size, null)
 query = try(tile.value.query, null)
 time_frame_shift = try(tile.value.time_frame_shift, null)
 type = try(tile.value.type, null)
 unknowns = try(tile.value.unknowns, null)
 visualization = try(tile.value.visualization, null)

 dynamic "bounds" {
 for_each = tile.value.bounds != null ? [tile.value.bounds]: []

 content {
 height = bounds.value.height
 left = bounds.value.left
 top = bounds.value.top
 width = bounds.value.width
 unknowns = try(bounds.value.unknowns, null)
 }
 }

 dynamic "filter" {
 for_each = tile.value.filter != null ? [tile.value.filter]: []

 content {
 timeframe = try(filter.value.timeframe, null)
 unknowns = try(filter.value.unknowns, null)

 dynamic "management_zone" {
 for_each = filter.value.management_zone != null ? [filter.value.management_zone]: []

 content {
 id = management_zone.value.id
 description = try(management_zone.value.description, null)
 name = try(management_zone.value.name, null)
 unknowns = try(management_zone.value.unknowns, null)
 }
 }
 }
 }

 dynamic "filter_config" {
 for_each = tile.value.filter_config != null ? [tile.value.filter_config]: []

 content {
 custom_name = filter_config.value.custom_name
 default_name = filter_config.value.default_name
 type = filter_config.value.type
 unknowns = try(filter_config.value.unknowns, null)

 dynamic "chart_config" {
 for_each = filter_config.value.chart_config != null ? [filter_config.value.chart_config]: []

 content {
 type = chart_config.value.type
 axis_limits = try(chart_config.value.axis_limits, null)
 left_axis_custom_unit = try(chart_config.value.left_axis_custom_unit, null)
 right_axis_custom_unit = try(chart_config.value.right_axis_custom_unit, null)
 legend = try(chart_config.value.legend, null)
 unknowns = try(chart_config.value.unknowns, null)

 dynamic "result_metadata" {
 for_each = try(chart_config.value.result_metadata, {})

 content {
 dynamic "config" {
 for_each = try(result_metadata.value.config, {})

 content {
 custom_color = try(config.value.custom_color, null)
 key = try(config.value.key, null)
 last_modified = try(config.value.last_modified, null)
 unknowns = try(config.value.unknowns, null)
 }
 }
 }
 }

 dynamic "series" {
 for_each = try(chart_config.value.series, {})

 content {
 aggregation = series.value.aggregation
 aggregation_rate = try(series.value.aggregation_rate, null)
 entity_type = series.value.entity_type
 metric = series.value.metric
 percentile = try(series.value.percentile, null)
 sort_ascending = try(series.value.sort_ascending, null)
 sort_column = try(series.value.sort_column, null)
 type = series.value.type
 unknowns = try(series.value.unknowns, null)

 dynamic "dimension" {
 for_each = try(series.value.dimension, {})

 content {
 entity_dimension = try(dimension.value.entity_dimension, null)
 id = dimension.value.id
 name = try(dimension.value.name, null)
 unknowns = try(dimension.value.unknowns, null)
 values = try(dimension.value.values, null)
 }
 }
 }
 }
 }
 }

 dynamic "filters" {
 for_each = filter_config.value.filters != null ? [filter_config.value.filters]: []

 content {
 dynamic "filter" {
 for_each = try(filters.value.filter, {})

 content {
 entity_type = filter.value.entity_type

 dynamic "match" {
 for_each = try(filter.value.match, {})

 content {
 key = match.value.key
 values = try(match.value.values, null)
 }
 }
 }
 }
 }
 }
 }
 }

 dynamic "visualization_config" {
 for_each = tile.value.visualization_config != null ? [tile.value.visualization_config]: []

 content {
 has_axis_bucketing = try(visualization_config.value.has_axis_bucketing, null)
 unknowns = try(visualization_config.value.unknowns, null)
 }
 }
 }
 }
}
