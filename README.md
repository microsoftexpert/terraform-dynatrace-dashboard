# 🔷 Dynatrace **Dashboard** Terraform Module

> Manages a Dynatrace HCL-typed dashboard — its metadata and its caller-keyed collection of tiles — as
> a single composite unit, targeting `dynatrace-oss/dynatrace ~> 1.98` (`dynatrace_dashboard`).

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/dynatrace--oss%2Fdynatrace-~%3E1.98-1496FF?logo=dynatrace&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-composite-8957E5)
![Resources](https://img.shields.io/badge/resources-1_keystone-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-0A2540)

---

## 🧩 Overview

- 🎯 Manages exactly one `dynatrace_dashboard.this` keystone resource per module instance.
- 🧷 Owns a single-instance `dashboard_metadata` object (name, owner, tags, dynamic filters, global
 management-zone filter) rendered as one nested block inside the keystone.
- 🧱 Owns a caller-keyed `map(object({...}))` of tiles (`var.tile`), rendered as a single `dynamic
 "tile"` block nested inside the keystone — **not** a separate child resource. Each tile carries its
 own four nested sub-blocks (`bounds`, `filter`, `filter_config`, `visualization_config`), each
 mirrored to full depth.
- 🚫 Produces an **empty, inert dashboard shell** (no tiles) when `var.tile` is left at its default
 `{}` — the secure, non-negotiable default.
- ⚠️ **This is the provider's own deprecated typed-dashboard surface.** The provider's docs page for
 `dynatrace_dashboard` is filed under `subcategory: "Deprecated"` and recommends
 `dynatrace_json_dashboard` instead, because the typed schema "frequently falls behind" real dashboard
 capability. The resource is fully functional and not scheduled for removal, but this fact belongs in
 every build-vs-buy decision between this module and the sibling `terraform-dynatrace-json-dashboard`.
 See § Schema notes that bite.
- 🔗 Emits an `id` sibling modules reference — `terraform-dynatrace-dashboard-sharing` consumes it as
 `dashboard_id` to configure sharing/access independently of this module's tile content.

> 💡 **Why it matters:** A dashboard is the most visible, most frequently hand-edited artifact most
> Dynatrace users interact with day to day. Managing it as typed HCL — rather than a hand-exported JSON
> blob — gives reviewers a real diff on tile-by-tile changes and catches out-of-range enum values
> (tile type, visualization, axis units) at `plan` time. Where the typed schema cannot express a
> configuration the Dynatrace UI can, the sibling `terraform-dynatrace-json-dashboard` module is the
> documented escape hatch, not a raw `unknowns` string fought into submission.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
graph LR
 classDef thisModule fill:#1496FF,color:#FFFFFF,stroke:#0A2540,stroke-width:2px;
 classDef keystone fill:#0A2540,color:#FFFFFF,stroke:#0A2540,stroke-width:1px;
 classDef sibling fill:#E8EAED,color:#1A1A1A,stroke:#C7CCD1,stroke-width:1px;

 THIS["terraform-dynatrace-dashboard"]:::thisModule
 RES["dynatrace_dashboard"]:::keystone
 SHARING["terraform-dynatrace-dashboard-sharing"]:::sibling
 JSON["terraform-dynatrace-json-dashboard"]:::sibling

 THIS -->|"manages as keystone this"| RES
 RES -->|"id consumed as dashboard_id"| SHARING
 JSON -.->|"classic raw-JSON alternative, not consumed"| THIS
```

*(Validated via the Mermaid Chart MCP — `valid: true`.)*

This module has no upstream -module dependency of its own (see SCOPE.md "Consumes" — none). One
sibling module consumes its `id` output: `terraform-dynatrace-dashboard-sharing` uses it as `dashboard_id`
to configure who can view/edit the dashboard, independently of this module's tile layout. A second
sibling, `terraform-dynatrace-json-dashboard`, is drawn as a **dotted, non-consuming** edge — it is not
wired to this module's output at all; it is the provider-recommended alternative **instead of** this
module, for dashboards whose configuration this typed schema cannot fully express (see the `unknowns`
discussion below).

---

## 🧬 What this builds

```mermaid
graph TD
 classDef thisModule fill:#1496FF,color:#FFFFFF,stroke:#0A2540,stroke-width:2px;
 classDef keystone fill:#0A2540,color:#FFFFFF,stroke:#0A2540,stroke-width:1px;
 classDef nested fill:#13345C,color:#FFFFFF,stroke:#1496FF,stroke-width:1px;
 classDef io fill:#E8EAED,color:#1A1A1A,stroke:#C7CCD1,stroke-width:1px;

 VUNK["var.unknowns"]:::io
 VMETA["var.dashboard_metadata"]:::io
 VTILE["var.tile"]:::io

 subgraph RESOURCE["dynatrace_dashboard.this (keystone)"]
 direction TB
 META["dashboard_metadata block — single nested object, max_items 1"]:::nested
 TILEBLOCK["dynamic tile block — owned nested collection, no max_items"]:::nested
 UNKNOWNS["unknowns — root passthrough attribute"]:::nested
 end

 class RESOURCE thisModule

 OUTID["output: id"]:::io
 OUTKEYS["output: tile_keys"]:::io

 VMETA -->|"rendered into"| META
 VTILE -->|"for_each rendered into"| TILEBLOCK
 VUNK -->|"passed through to"| UNKNOWNS
 RESOURCE -->|"exposes"| OUTID
 VTILE -->|"keys of"| OUTKEYS
```

*(Validated via the Mermaid Chart MCP — `valid: true`.)*

**Resource inventory:** one resource, `dynatrace_dashboard.this`. There is no separate
`dynatrace_dashboard_tile` resource — `tile` is a repeatable `block_type` nested directly inside this
single resource, and `dashboard_metadata` is a single-instance (`max_items: 1`) nested block, also
inside the same resource. The diagram intentionally draws both **inside** the keystone box, not as
separate child-resource boxes, because neither has an independent Terraform address or provider-side
ID of its own.

---

## ✅ Provider / Versions

| Item | Value |
|---|---|
| Terraform version floor | `>= 1.12.0` |
| Provider pin | `dynatrace-oss/dynatrace ~> 1.98` |
| Provider block | None — the caller configures `provider "dynatrace" {}` outside this module |
| Schema confirmed against | `dynatrace-oss/dynatrace` v1.100.0, the live provider schema (registry doc id `12716989`) and `terraform providers schema -json` |

**Schema notes that bite:**

- **This resource is filed under `subcategory: "Deprecated"` in the provider's own documentation.**
 The docs page opens with: *"This resource frequently falls behind due to the constant
 additions/changes to the dashboard schema, instead it is recommended to use
 `dynatrace_json_dashboard` which allows to send the full JSON payload."* This is a documentation-level
 steer from the provider maintainers, not a Terraform-schema `Deprecated` marker on the resource
 itself — `dynatrace_dashboard` plans and applies normally and is not scheduled for removal — but it
 is a load-bearing fact for anyone choosing between this module and
 `terraform-dynatrace-json-dashboard`, and it is surfaced here, not buried in SCOPE.md alone.
- **`unknowns` passthrough exists at nearly every nesting level:** the resource root, `dashboard_metadata`,
 `dashboard_metadata.dynamic_filters`, `dashboard_metadata.filter`, `dashboard_metadata.filter.management_zone`,
 `tile`, `tile.bounds`, `tile.filter`, `tile.filter.management_zone`, `tile.filter_config`,
 `tile.filter_config.chart_config`, and `tile.visualization_config` all carry their own `unknowns`
 string field — a classic-Config-API-style escape hatch present even on this nominally modern, typed
 resource. Its presence at this many levels is the schema-level tell that some tile/visualization
 configurations achievable in the Dynatrace UI are not fully expressible via this typed object schema.
 If a specific configuration cannot be expressed here, consider `terraform-dynatrace-json-dashboard`
 (full JSON payload, full UI parity) before fighting this module's typed contract with raw passthrough
 strings.
- **`tile.tile_type`'s documented closed enum does not match the resource's own example usage.** The
 live schema states `tile_type` "Must be either `APPLICATION_WORLDMAP`, `RESOURCES`,
 `THIRD_PARTY_MOST_ACTIVE`, `UEM_CONVERSIONS_PER_GOAL`, `PROCESS_GROUPS_ONE` or `HOST`" — and this
 module's `variables.tf` `validation {}` block enforces exactly that six-value list, correctly, per
 house style (never invent an enum value the schema doesn't literally document). However, the same
 provider docs page's own **"Resource Example Usage"** block uses `tile_type = "MARKDOWN"`,
 `tile_type = "HOSTS"`, and `tile_type = "CUSTOM_CHARTING"` — none of which appear in the documented
 six-value list, and which are much closer to the tile types a real Dynatrace dashboard actually uses.
 **This is a real, confirmed discrepancy in the provider's own documentation, not an authoring
 error in this module.** Practically: a caller who supplies a realistic `tile_type` (e.g. `"MARKDOWN"`
 for a text tile, `"CUSTOM_CHARTING"` for a metric chart) will fail this module's `plan`-time
 validation, even though that exact value appears in the provider's own example. Until this is
 reconciled against a live environment (verify which set of values the API actually accepts for your
 pinned provider version), treat the current six-value validation as narrower than real-world usage
 may require, and budget time to re-verify `tile_type`'s true accepted values before relying on this
 module for markdown- or chart-type tiles in production. See § Example Library and § Troubleshooting.
- **`metadata` is schema-technically `Optional`, not `Read-Only` — but the provider marks the whole
 block `Deprecated`** with the note "exists for backwards compatibility but shouldn't get specified
 anymore." This module does not expose `metadata` as a caller input at all (no `metadata` variable, no
 corresponding block in `main.tf`) — a deliberate exclusion, not a schema-enforced impossibility.
- **`dashboard_metadata.shared` and `dashboard_metadata.sharing_details` are excluded by design.** Both
 are marked `Deprecated` in the live schema with the identical message: "Please use the resource
 `dynatrace_dashboard_sharing` to configure share settings." This module does not expose either field;
 sharing is owned by the sibling `terraform-dynatrace-dashboard-sharing` module, which consumes this
 module's `id` as `dashboard_id`.
- **`tile` and `dashboard_metadata` have no independent Terraform address or provider-assigned ID.**
 There is nothing to reference via `<keystone>.this.id` for an individual tile — `outputs.tf` exposes
 `tile_keys` as the Terraform-side `for_each` key set only, not a provider identity.
- **`management_zone` is modeled as a single nested object, not a collection**, on both
 `dashboard_metadata.filter` and `tile.filter`. The live schema's nested block for this carries no
 `max_items` key at all, but the singular wording ("the management zone this dashboard/tile applies
 to") and the fact that every real-world dashboard/tile scoping need is satisfied by one active
 management-zone filter make a single optional object the faithful modeling choice — a documented
 judgment call, not a schema-enforced constraint. Re-verify if a future provider revision documents
 multiple simultaneous management-zone filters.
- **`generic_tag_filters` renders only when its `filter` map is non-empty**, mirroring the
 `min_items: 1`-aware rendering pattern established in `terraform-dynatrace-management-zone`'s `rules`
 handling — an explicitly empty wrapper would be invalid per the live schema's `min_items: 1` on the
 nested `filter` set.
- **`tile.type` exists only "for backwards compatibility"** per the schema's own description, which
 explicitly discourages its use in favor of `tile.visualization`. It is exposed here because the live
 schema still accepts it, but this module does not infer or default a value for it.
- **Per-field force-new/immutability was not fully enumerated beyond the top-level attribute/block
 shape** during this module's Discovery pass (SCOPE.md flags this explicitly, given the resource's
 ~40KB raw schema size). Do not assume a field is safely mutable in place without checking the live
 schema for your pinned provider version first.

---

## 🔑 Required OAuth Scopes / API Token Permissions

*(Sourced verbatim from this module's SCOPE.md, itself resolved directly against
the live provider schema for `dynatrace_dashboard` — registry doc id `12716989` — not re-derived here.)*

- **VERIFIED — this resource is legacy API-token-only.** The resource's own documentation states,
 verbatim: *"This resource requires the API token scopes **Read configuration** (`ReadConfig`) and
 **Write configuration** (`WriteConfig`)."* No OAuth client-credential scope, no platform-token
 equivalent, and no Settings 2.0 scope (`settings:objects:read`/`write` or
 `settings.read`/`settings.write`) is documented anywhere on this resource's page.
- **Do not provision an OAuth-only or platform-token-only provider configuration and expect it to
 authenticate `dynatrace_dashboard` calls.** Provision a legacy Dynatrace API token with `ReadConfig`
 and `WriteConfig` — there is no OAuth alternative to fall back to for this specific resource.
- This module does not touch IAM or Automation resources — no `account-idm-*` or `automation:*`
 scopes are needed.
- ⚠️ Do not assume this API-token-only status carries across every sibling module in the dashboard
 domain. Verify each resource's auth support independently — for example, some other
 `dynatrace_dashboards_*` singleton resources in this catalog document Settings-2.0-style OAuth scopes
 in addition to API-token permissions; `dynatrace_dashboard` and `dynatrace_dashboard_sharing` do not.

## Dynatrace Prerequisites

*(Sourced verbatim from this module's SCOPE.md.)*

- A legacy Dynatrace API token provisioned with the `ReadConfig` and `WriteConfig` token permissions —
 this is the only auth mechanism this resource accepts.
- No ActiveGate, ingest-source, or synthetic-location prerequisites apply to this resource.
- If scoping a `dashboard_metadata.filter.management_zone` or `tile.filter.management_zone`, the
 referenced management zone must already exist (e.g. owned by `terraform-dynatrace-management-zone`).

---

## 📁 Module Structure

| File | Role |
|---|---|
| `providers.tf` | `required_version`, `required_providers` pin — no `provider {}` block |
| `variables.tf` | `unknowns`, `dashboard_metadata`, `tile` — the `object`-typed contract, a `locals` block holding seven canonical enum lists, and six `validation {}` blocks (including two `flatten`-based multi-level traversals over nested `tile.filter_config.chart_config` fields) |
| `main.tf` | Thin, total renderer: single `dynatrace_dashboard.this` keystone with a conditionally-rendered `dashboard_metadata` block and a `dynamic "tile"` block carrying four of its own nested dynamic sub-blocks |
| `outputs.tf` | `id`, `tile_keys` |
| `README.md` | This file |
| `SCOPE.md` | The cross-module contract for this domain |
| `examples/` | Runnable example snippets referenced from § Example Library |

---

## ⚙️ Quick Start

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Production Overview"
    owner = "platform-engineering"
  }
}
```

The caller configures the `dynatrace` provider (a legacy API token with `ReadConfig`/`WriteConfig` —
see § Required OAuth Scopes / API Token Permissions above) themselves, outside this module. This call
alone creates a dashboard shell with metadata but **no tiles** — an inert, empty dashboard; see §
Example Library for how to add tile content.

A runnable copy of this example lives at `examples/quickstart/main.tf`.

---

## 🔌 Cross-Module Contract

*(Tables below match SCOPE.md exactly.)*

**Consumes**

| Input | Type | Source module |
|---|---|---|
| *(none)* | | This module has no required cross-module inputs; `tile` entries may optionally reference metric/entity identifiers the caller supplies directly (Dynatrace query strings, not cross-module resource IDs). |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Dashboard ID | `terraform-dynatrace-dashboard-sharing` (as `dashboard_id`); reference for any tile/document hyperlink needing this dashboard's ID |
| `tile_keys` | The caller-chosen keys of the configured `tile` map | Reference only; tiles have no independent identity of their own |

---

## 📚 Example Library

> ⚠️ **Read before using this section.** As documented in § Schema notes that bite, `tile.tile_type`'s
> currently enforced closed enum (`APPLICATION_WORLDMAP`, `RESOURCES`, `THIRD_PARTY_MOST_ACTIVE`,
> `UEM_CONVERSIONS_PER_GOAL`, `PROCESS_GROUPS_ONE`, `HOST`) is narrower than the tile types the
> provider's own example usage relies on (`MARKDOWN`, `HOSTS`, `CUSTOM_CHARTING`). Examples below that
> need a markdown- or chart-flavored tile use `tile_type = "HOST"` — the enum value in this module's
> current validation closest in spirit to a generic content tile — purely to satisfy this module's
> `plan`-time validation as authored today. This is called out inline on every affected example. Verify
> against your own environment before treating `"HOST"` as semantically meaningful for a markdown or
> custom-chart tile; do not copy these examples into production without first re-confirming
> `tile_type`'s real accepted values for your pinned provider version.

<details>
<summary><strong>1 · Minimal dashboard — no metadata, no tiles (secure-by-default inert shell)</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"
}
```

> 🔒 Both `dashboard_metadata` (default `null`) and `tile` (default `{}`) are omitted. `main.tf` renders
> `dynatrace_dashboard.this` with neither block present — this is technically legal to `plan`/`validate`
> per the Terraform schema, but a dashboard with no name/owner is unlikely to be a meaningful,
> apply-able Dynatrace dashboard in practice. Treat this as a schema/wiring smoke test, not a real
> deployment pattern.

</details>

<details>
<summary><strong>2 · Minimal dashboard with metadata only — no tiles</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Quarantine — Unpopulated"
    owner = "platform-engineering"
  }
}
```

> 🔒 A real, named, owned dashboard that still matches zero tile content — a safe staging point before
> the caller finalizes tile layout.

</details>

<details>
<summary><strong>3 · Single markdown-flavored tile</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Runbook Header"
    owner = "platform-engineering"
  }

  tile = {
    runbook-header = {
      name      = "Runbook"
      tile_type = "HOST" # see the Example Library caveat above — real-world markdown tiles use
      # tile_type = "MARKDOWN" in the provider's own docs, which this module's
      # current validation does not accept
      configured = true
      markdown   = "## Payments platform — on-call runbook\n\nEscalate to #payments-oncall."
      bounds = {
        top    = 0
        left   = 0
        width  = 684
        height = 76
      }
    }
  }
}
```

> ⚠️ See the caveat at the top of this section — `tile_type` here is a schema-validation-compliant
> placeholder, not necessarily the value the Dynatrace API expects for a genuine markdown tile.

</details>

<details>
<summary><strong>4 · Metric chart tile — single series, single value</strong></summary>

```hcl
tile = {
  cpu-available = {
    name       = "CPU Available"
    tile_type  = "HOST" # see Example Library caveat
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 304
      height = 152
    }
    filter = {
      timeframe = "-1h"
    }
    filter_config = {
      custom_name  = "CPU available"
      default_name = "Custom chart"
      type         = "HOST"
      chart_config = {
        type   = "SINGLE_VALUE"
        legend = true
        series = {
          cpu-avail = {
            aggregation      = "AVG"
            aggregation_rate = "TOTAL"
            entity_type      = "HOST"
            metric           = "builtin:host.cpu.usage"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = true
          }
        }
      }
    }
  }
}
```

> ℹ️ `filter_config.type` is a genuinely closed, 51-value enum (`valid_filter_config_types` in
> `variables.tf`) and is enforced by its own `validation {}` block — `HOST` here is a real, accepted
> value for that field, independent of the `tile_type` caveat above.

</details>

<details>
<summary><strong>5 · Timeseries chart with two dimensioned series</strong></summary>

```hcl
tile = {
  network-throughput = {
    name       = "Network Throughput"
    tile_type  = "HOST"
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 418
      height = 304
    }
    filter_config = {
      custom_name  = "Traffic in/out"
      default_name = "Custom chart"
      type         = "HOST"
      chart_config = {
        type   = "TIMESERIES"
        legend = true
        series = {
          traffic-in = {
            aggregation      = "SUM_DIMENSIONS"
            aggregation_rate = "TOTAL"
            entity_type      = "HOST"
            metric           = "builtin:host.net.nic.trafficIn"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = false
            dimension = {
              per-host = {
                id   = "0"
                name = "dt.entity.host"
              }
            }
          }
          traffic-out = {
            aggregation      = "SUM_DIMENSIONS"
            aggregation_rate = "TOTAL"
            entity_type      = "HOST"
            metric           = "builtin:host.net.nic.trafficOut"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = true
            dimension = {
              per-host = {
                id   = "0"
                name = "dt.entity.host"
              }
            }
          }
        }
      }
    }
  }
}
```

> 💡 Each `series` and `dimension` entry is a caller-keyed map (for_each convention), not a list —
> the live schema places no `max_items` on either, and a real timeseries chart commonly charts more
> than one metric series split by more than one dimension.

</details>

<details>
<summary><strong>6 · Chart with custom axis units and axis limits</strong></summary>

```hcl
tile = {
  disk-latency = {
    name       = "Disk Latency"
    tile_type  = "HOST"
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 342
      height = 304
    }
    filter_config = {
      custom_name  = "Disk latency"
      default_name = "Custom chart"
      type         = "HOST"
      chart_config = {
        type                   = "TIMESERIES"
        legend                 = true
        left_axis_custom_unit  = "MilliSecond"
        right_axis_custom_unit = "Percent"
        axis_limits = {
          left  = 0
          right = 100
        }
        series = {
          latency = {
            aggregation      = "AVG"
            aggregation_rate = "TOTAL"
            entity_type      = "HOST"
            metric           = "builtin:host.disk.avgReadWriteTime"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = true
          }
        }
      }
    }
  }
}
```

> ℹ️ `left_axis_custom_unit`/`right_axis_custom_unit` share the same 58-value closed enum
> (`valid_chart_axis_units` in `variables.tf`) — both are enforced by the same `validation {}` block.

</details>

<details>
<summary><strong>7 · Result-metadata coloring — custom series colors</strong></summary>

```hcl
tile = {
  pod-phase-breakdown = {
    name       = "Pod Phase Breakdown"
    tile_type  = "HOST"
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 304
      height = 304
    }
    filter_config = {
      custom_name  = "Pods"
      default_name = "Custom chart"
      type         = "KUBERNETES_CLUSTER"
      chart_config = {
        type   = "PIE"
        legend = true
        series = {
          pod-phase = {
            aggregation      = "SUM_DIMENSIONS"
            aggregation_rate = "TOTAL"
            entity_type      = "CLOUD_APPLICATION"
            metric           = "builtin:cloud.kubernetes.workload.pods"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = true
            dimension = {
              phase = {
                id   = "1"
                name = "Pod phase"
              }
            }
          }
        }
        result_metadata = {
          colors = {
            config = {
              running = {
                custom_color = "#64bd64"
              }
              failed = {
                custom_color = "#ff0000"
              }
            }
          }
        }
      }
    }
  }
}
```

> ℹ️ `result_metadata` and its nested `config` are both caller-keyed maps with no documented
> `max_items` — modeled as `map(object({...}))` per for_each convention even though a chart
> typically renders one `result_metadata` entry with one `config` per charted series/dimension value.

</details>

<details>
<summary><strong>8 · Entity/tag filter on a tile — `filter_config.filters`</strong></summary>

```hcl
tile = {
  k8s-hosts-only = {
    name       = "K8s-backed hosts — disk usage"
    tile_type  = "HOST"
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 418
      height = 304
    }
    filter_config = {
      custom_name  = "Disk usage %"
      default_name = "Custom chart"
      type         = "HOST"
      chart_config = {
        type   = "TIMESERIES"
        legend = true
        series = {
          disk-used-pct = {
            aggregation      = "AVG"
            aggregation_rate = "TOTAL"
            entity_type      = "HOST"
            metric           = "builtin:host.disk.usedPct"
            type             = "LINE"
            sort_ascending   = false
            sort_column      = true
          }
        }
      }
      filters = {
        filter = {
          k8s-tech = {
            entity_type = "HOST"
            match = {
              software-tech = {
                key    = "HOST_SOFTWARE_TECH"
                values = ["KUBERNETES"]
              }
            }
          }
        }
      }
    }
  }
}
```

</details>

<details>
<summary><strong>9 · Dashboard-level management-zone filter</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Production (zone-scoped)"
    owner = "platform-engineering"
    filter = {
      timeframe = "-2h"
      management_zone = {
        # Pass a management zone module's `id` output here — this module does not manage
        # management zones itself. Placeholder shown for illustration.
        id = "7b1e4a9c-3f2d-4e11-9a6b-2c8d5f60b1a2"
      }
    }
  }
}
```

> 💡 In a real composition, set `id = module.management_zone.id` where `management_zone` is an
> instance of `terraform-dynatrace-management-zone`. This module does not manage management zones and does
> not validate that the referenced ID exists — an invalid ID surfaces as an `apply`-time API error, not
> a `plan`-time one.

</details>

<details>
<summary><strong>10 · Tile-level management-zone override</strong></summary>

```hcl
tile = {
  payments-only-view = {
    name       = "Payments hosts only"
    tile_type  = "HOST"
    configured = true
    bounds = {
      top    = 0
      left   = 0
      width  = 304
      height = 152
    }
    filter = {
      timeframe = "-30m"
      management_zone = {
        id = "7b1e4a9c-3f2d-4e11-9a6b-2c8d5f60b1a2"
      }
    }
  }
}
```

> ℹ️ `tile.filter` "overrides dashboard's filter" per the live schema's own description — a tile-level
> `management_zone` narrows that one tile independently of `dashboard_metadata.filter.management_zone`.

</details>

<details>
<summary><strong>11 · Dynamic filters with a generic tag filter</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Tag-filterable overview"
    owner = "platform-engineering"
    dynamic_filters = {
      filters              = ["OS_TYPE", "KUBERNETES_CLUSTER", "TAG_KEY:cost-center"]
      tag_suggestion_types = ["HOST"]
      generic_tag_filters = {
        filter = {
          cost-center-filter = {
            entity_types = ["HOST", "PROCESS_GROUP_INSTANCE"]
            name         = "Cost center"
            tag_key      = "cost-center"
          }
        }
      }
    }
  }
}
```

> ⚠️ `dynamic_filters.filters` is validated against the documented 11-value enum plus a
> `"TAG_KEY:<tagname>"`-prefixed pattern (`valid_dynamic_filter_values` in `variables.tf`) — the
> `startswith(..., "TAG_KEY:")` check is the one place this module validates a string-prefix pattern
> rather than a plain closed set, since Terraform's type system alone cannot express "enum value, or
> a prefixed arbitrary string."

</details>

<details>
<summary><strong>12 · Tags, valid_filter_keys, and tiles_name_size</strong></summary>

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name              = "Payments — Tagged overview"
    owner             = "platform-engineering"
    tags              = ["payments", "production", "tier-1"]
    tiles_name_size   = "large"
    valid_filter_keys = ["HOST", "SERVICE"]
    consistent_colors = true
    preset            = false
  }
}
```

> ℹ️ `tiles_name_size` has no documented enum or default in the live schema ("No documentation
> available" beyond the attribute's existence) — left as a plain optional string rather than an
> invented enum, per house style.

</details>

<details>
<summary><strong>13 · Visualization-config tile — USQL query with axis bucketing</strong></summary>

```hcl
tile = {
  session-funnel = {
    name       = "Session drop-off"
    tile_type  = "HOST" # see Example Library caveat
    configured = true
    query      = "SELECT sessionCount FROM usersession WHERE application = \"Payments Portal\""
    bounds = {
      top    = 0
      left   = 0
      width  = 418
      height = 304
    }
    visualization_config = {
      has_axis_bucketing = true
    }
  }
}
```

> ℹ️ `query` is a [user session query (USQL)](https://www.dynatrace.com/support/help/shortlink/usql-info)
> string per the live schema — this module does not parse or validate USQL syntax; an invalid query
> string is an `apply`-time API error.

</details>

<details>
<summary><strong>14 · Multi-tile at scale — six tiles via for_each, one per closed <code>tile_type</code> enum value</strong></summary>

```hcl
locals {
  # One tile per every currently-accepted tile_type value (see § Schema notes that bite for why this
  # list is narrower than a real dashboard would typically use).
  overview_tiles = {
    worldmap        = { tile_type = "APPLICATION_WORLDMAP", label = "Application world map" }
    resources       = { tile_type = "RESOURCES", label = "Resource usage" }
    third_party     = { tile_type = "THIRD_PARTY_MOST_ACTIVE", label = "Most active third parties" }
    uem_conversions = { tile_type = "UEM_CONVERSIONS_PER_GOAL", label = "UEM conversions per goal" }
    process_groups  = { tile_type = "PROCESS_GROUPS_ONE", label = "Process groups" }
    hosts           = { tile_type = "HOST", label = "Hosts" }
  }
}

module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Six-tile overview"
    owner = "platform-engineering"
  }

  tile = {
    for key, t in local.overview_tiles : key => {
      name       = t.label
      tile_type  = t.tile_type
      configured = true
      bounds = {
        top    = 0
        left   = index(keys(local.overview_tiles), key) * 304
        width  = 304
        height = 152
      }
    }
  }
}
```

> ⚠️ Each map key (`worldmap`, `resources`, …) becomes the `for_each` key — never a list index — so
> adding a seventh tile later does not perturb the other six tiles' Terraform addresses or force any of
> them to be recreated.

</details>

<details>
<summary><strong>15 · 🏗️ End-to-end composition — dashboard → dashboard sharing</strong></summary>

Wires this module's `id` output into `terraform-dynatrace-dashboard-sharing`'s `dashboard_id` input,
configuring who can view/edit the dashboard independently of its tile layout.

```hcl
module "dashboard" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard.git?ref=v1.0.0"

  dashboard_metadata = {
    name  = "Payments — Production Overview"
    owner = "platform-engineering"
    tags  = ["payments", "production"]
  }

  tile = {
    runbook-header = {
      name       = "Runbook"
      tile_type  = "HOST" # see Example Library caveat
      configured = true
      markdown   = "## Payments platform — production overview"
      bounds = {
        top    = 0
        left   = 0
        width  = 684
        height = 76
      }
    }
  }
}

module "dashboard_sharing" {
  source = "git::https://github.com/microsoftexpert/terraform-dynatrace-dashboard-sharing.git?ref=v1.0.0"

  # Implicit reference — never depends_on. This module's `id` output is exactly what
  # terraform-dynatrace-dashboard-sharing's variables.tf documents as the expected `dashboard_id` input.
  dashboard_id = module.dashboard.id

  # terraform-dynatrace-dashboard-sharing defaults `enabled` to false (private) per its own
  # secure-by-default posture — set explicitly to true to make this sharing grant active.
  enabled = true

  permissions = {
    payments-team = {
      id    = "7c2e8f1a-6b3d-4a90-9e5c-1f8a2d4b6c90"
      level = "EDIT"
      type  = "GROUP"
    }
  }
}

output "dashboard_id" {
  value = module.dashboard.id
}

output "dashboard_sharing_id" {
  value = module.dashboard_sharing.id
}
```

> 🔒 Both this module and `terraform-dynatrace-dashboard-sharing` are legacy API-token-only
> (`ReadConfig`/`WriteConfig`) — a single correctly-scoped API token authenticates both resources in
> this composition; no OAuth client credential authenticates either.
>
> ⚠️ Both modules' underlying resources are provider-documented as `subcategory: "Deprecated"` in favor
> of the `dynatrace_json_dashboard`/`dynatrace_dashboard_sharing`-as-child-of-`dynatrace_json_dashboard`
> path — review that trade-off (see § Overview and § Schema notes that bite) before standardizing new
> production dashboards on this composition.

A runnable copy of this composition lives at `examples/end-to-end/main.tf`.

</details>

---

## 📥 Inputs

| Variable | Type | Required | Default | Notes |
|---|---|---|---|---|
| `unknowns` | `string` | No | `null` | Root-level classic-Config-API-style passthrough escape hatch. See § Schema notes that bite. |
| `dashboard_metadata` | `object({...})` | No | `null` | Single-instance dashboard metadata (name, owner, tags, dynamic filters, global management-zone filter). `name`/`owner` required whenever set. |
| `tile` | `map(object({...}))` | No | `{}` | Caller-keyed collection of tiles. Empty map renders no `tile` blocks at all — the secure-by-default empty dashboard shell. |

<details>
<summary><strong>Full <code>var.dashboard_metadata</code> object schema</strong></summary>

```hcl
object({
 name = string # required whenever dashboard_metadata is set
 owner = string # required whenever dashboard_metadata is set
 consistent_colors = optional(bool)
 preset = optional(bool, false)
 tags = optional(set(string))
 tiles_name_size = optional(string) # no documented enum
 unknowns = optional(string) # escape hatch
 valid_filter_keys = optional(set(string))

 dynamic_filters = optional(object({
 filters = set(string) # required; enum (11 values) ∪ "TAG_KEY:<tagname>" prefix
 tag_suggestion_types = optional(set(string))
 unknowns = optional(string)
 generic_tag_filters = optional(object({
 filter = optional(map(object({ # caller-keyed; >=1 entry required if rendered at all
 entity_types = set(string) # required
 name = optional(string)
 suggestions_from_entity_type = optional(string)
 tag_key = optional(string)
 })), {})
 }))
 }))

 filter = optional(object({
 timeframe = optional(string)
 unknowns = optional(string)
 management_zone = optional(object({
 id = string # required — a management-zone module's `id` output
 description = optional(string)
 name = optional(string)
 unknowns = optional(string)
 }))
 }))
})
```

</details>

<details>
<summary><strong>Full <code>var.tile</code> object schema (per map entry)</strong></summary>

```hcl
map(object({
 name = string # required
 tile_type = string # required — closed enum (6 values, see Schema notes that bite)
 assigned_entities = optional(list(string))
 auto_refresh_disabled = optional(bool)
 chart_visible = optional(bool)
 configured = optional(bool)
 custom_name = optional(string)
 exclude_maintenance_windows = optional(bool)
 limit = optional(number)
 markdown = optional(string)
 metric = optional(string)
 name_size = optional(string) # enum: small | medium | large
 query = optional(string) # USQL string
 time_frame_shift = optional(string)
 type = optional(string) # deprecated in favor of `visualization`
 unknowns = optional(string)
 visualization = optional(string) # enum, 6 values

 bounds = optional(object({
 height = number # required
 left = number # required
 top = number # required
 width = number # required
 unknowns = optional(string)
 }))

 filter = optional(object({
 timeframe = optional(string)
 unknowns = optional(string)
 management_zone = optional(object({
 id = string # required
 description = optional(string)
 name = optional(string)
 unknowns = optional(string)
 }))
 }))

 filter_config = optional(object({
 custom_name = string # required
 default_name = string # required
 type = string # required — closed enum, 51 values
 unknowns = optional(string)

 chart_config = optional(object({
 type = string # required — no documented enum
 axis_limits = optional(map(number))
 left_axis_custom_unit = optional(string) # enum, 58 values, shared with right_axis_custom_unit
 right_axis_custom_unit = optional(string) # enum, 58 values
 legend = optional(bool)
 unknowns = optional(string)
 result_metadata = optional(map(object({
 config = optional(map(object({
 custom_color = optional(string)
 key = optional(string)
 last_modified = optional(number)
 unknowns = optional(string)
 })), {})
 })), {})
 series = optional(map(object({
 aggregation = string # required
 aggregation_rate = optional(string)
 entity_type = string # required
 metric = string # required
 percentile = optional(number)
 sort_ascending = optional(bool)
 sort_column = optional(bool)
 type = string # required — closed enum: AREA | BAR | LINE
 unknowns = optional(string)
 dimension = optional(map(object({
 entity_dimension = optional(bool)
 id = string # required
 name = optional(string)
 unknowns = optional(string)
 values = optional(set(string))
 })), {})
 })), {})
 }))

 filters = optional(object({
 filter = optional(map(object({
 entity_type = string # required
 match = optional(map(object({
 key = string # required
 values = optional(set(string))
 })), {})
 })), {})
 }))
 }))

 visualization_config = optional(object({
 has_axis_bucketing = optional(bool)
 unknowns = optional(string)
 }))
}))
```

Every enum's exhaustive value list lives in `variables.tf`'s `locals` block (seven canonical lists,
extracted directly from the live provider schema, `dynatrace-oss/dynatrace` v1.100.0) — re-derive from
the live schema if the provider pin is bumped and documented enum values change; do not hand-edit.

</details>

---

## 🧾 Outputs

| Output | Description | Sensitive |
|---|---|---|
| `id` | The Dynatrace-assigned ID of the dashboard. Pass this to `terraform-dynatrace-dashboard-sharing` as `dashboard_id`, or as a reference for any tile/document hyperlink needing this dashboard's ID — never hardcode a dashboard ID. | No |
| `tile_keys` | The caller-chosen keys of the configured `var.tile` map (the Terraform-side `for_each` key set, not a provider-assigned ID — tiles have no independent identity). | No |

---

## 🧠 Architecture Notes

- **Single keystone, no owned child resource.** `main.tf` is a thin, total renderer around exactly one
 `dynatrace_dashboard.this` resource. Both `dashboard_metadata` and `tile` are nested `block_type`s
 inside that one resource, not separate resources — there is no `<keystone>.this.id` cross-reference
 pattern to apply within this module because nothing else in the module has its own ID.
- **`dashboard_metadata` is gated on non-null, not rendered unconditionally.** `dynamic
 "dashboard_metadata" { for_each = var.dashboard_metadata != null ? [var.dashboard_metadata]: [] }` —
 omitting the variable omits the block from the resource body entirely, rather than submitting an
 empty/invalid block.
- **`tile` is a caller-keyed `map(object({...}))`, rendered via a single `dynamic "tile"` block with
 four of its own nested dynamic sub-blocks** (`bounds`, `filter`, `filter_config`,
 `visualization_config`), each independently gated on non-null presence within its parent tile.
 Deeply nested collections inside `filter_config` (`chart_config.series`, `chart_config.series.dimension`,
 `chart_config.result_metadata`, `chart_config.result_metadata.config`, `filters.filter`,
 `filters.filter.match`) are each their own caller-keyed map with their own `dynamic` block — the
 module mirrors the schema's real nesting depth rather than flattening it.
- **`for_each` over caller-keyed maps throughout, never `count`.** This applies at every repeatable
 level (`tile`, `series`, `dimension`, `result_metadata`, `config`, `filters.filter`, `match`,
 `generic_tag_filters.filter`) — adding or removing one entry at any level never re-indexes or forces
 recreation of any sibling entry at that level.
- **`generic_tag_filters` is conditionally rendered on non-empty `filter` map**, mirroring the
 `min_items: 1`-aware pattern from `terraform-dynatrace-management-zone`'s `rules` handling — the live
 schema requires at least one `filter` entry whenever `generic_tag_filters` is present at all.
- **`unknowns` passthrough is `try`-guarded at every level** and defaults to `null` everywhere — no
 undocumented passthrough properties are configured unless the caller explicitly sets one.
- **Environment-scoped, not account-scoped.** `dynatrace_dashboard` is bound to a single Dynatrace
 environment/tenant — contrast with the IAM/Account Management domain elsewhere in this catalog, which
 operates against `api.dynatrace.com` regardless of environment.
- **No secret-bearing fields.** Nothing in this resource's schema is `sensitive` — there is no
 credential-handling concern for this module, unlike cloud-connection or credentials modules
 elsewhere in the catalog.
- **`tile_type`'s enforced enum is narrower than real-world usage — see § Schema notes that bite.**
 This is the single most consequential open item for this module: the `validation {}` block correctly
 matches the schema's literal documented enum, but that enum appears to be stale or incomplete
 relative to the provider's own example usage. Do not widen the enum without re-verifying against the
 live API for your pinned provider version — do not silently drop the validation either.

---

## 🧱 Design Principles

| Concern | Safe default | Opt-out (caller must set explicitly) |
|---|---|---|
| Tile content (`var.tile`) | Defaults to `{}` — no `tile` blocks rendered at all; the dashboard is an empty, inert shell | Caller supplies one or more caller-keyed `tile` entries |
| Dashboard metadata (`var.dashboard_metadata`) | Defaults to `null` — no `dashboard_metadata` block rendered at all | Caller supplies `name` and `owner` (both required once set) |
| `unknowns` passthrough (root, `dashboard_metadata`, `tile`, and every `tile` sub-block) | Defaults to `null` everywhere — no undocumented passthrough properties configured | Caller sets `unknowns` explicitly only after considering `terraform-dynatrace-json-dashboard` as the better-fit alternative |
| Dashboard sharing / public access | Entirely out of this module's scope — a dashboard created by this module carries no sharing configuration until `terraform-dynatrace-dashboard-sharing` is separately applied against its `id` | Apply `terraform-dynatrace-dashboard-sharing` explicitly; that module's own secure defaults govern who can view/edit |
| Management-zone scoping (`dashboard_metadata.filter.management_zone`, `tile.filter.management_zone`) | Defaults to unset — no management-zone filter is applied | Caller supplies an explicit management-zone `id` (e.g. from `terraform-dynatrace-management-zone`'s `id` output) |
| Closed-enum fields (`tile_type`, `visualization`, `name_size`, `filter_config.type`, axis units, `series.type`, `dynamic_filters.filters`) | Every closed enum documented in the live schema (as literally stated) is enforced via a `validation {}` block — an out-of-range value fails at `terraform plan`, before any API call | N/A — non-negotiable type-level validation |
| Credential handling | Not applicable — `dynatrace_dashboard` carries no secret-bearing fields | N/A |

---

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin the module source to an explicit tag — `?ref=v1.0.0` — never a branch. This library is
**plan-only**: a human runs `terraform apply` from CI after reviewing the plan; no step in this
authoring/runbook process applies changes to a live Dynatrace environment.

---

## 🧪 Testing

`terraform validate` and `terraform fmt -check` prove the module is internally consistent — correct
HCL syntax, a satisfiable type schema, and closed-enum `validation` blocks catching out-of-range
`tile_type`, `visualization`, `name_size`, `filter_config.type`, chart axis units,
`chart_config.series.type`, and `dashboard_metadata.dynamic_filters.filters` values at `plan` time,
before any API call.

What `validate`/`fmt` **cannot** prove, because it requires a real environment and `terraform plan`
against a configured provider:

- Whether `tile_type`'s currently-enforced six-value enum is actually complete for your pinned provider
 version — see § Schema notes that bite for the confirmed discrepancy against the provider's own
 example usage. This is the single biggest testing gap for this module today.
- Whether a `series`'s `aggregation`/`type`/metric selector combination is semantically valid for the
 named metric.
- Whether a supplied `query` string is syntactically valid Dynatrace USQL.
- Whether the configured legacy API token actually carries `ReadConfig`/`WriteConfig` (an under-scoped
 or wrong-mechanism credential fails at `apply`, not `plan`).
- Whether a referenced `management_zone.id` actually exists in the target environment.

---

## 💬 Example Output

```
$ terraform output

id = "5f3a9c21-8b4d-4e77-a1f0-6d2c9b8e4a13"
tile_keys = [
 "runbook-header",
]
```

(Illustrative — actual Dynatrace-assigned Config API object IDs vary by environment.)

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with a 401/403 despite what looks like a valid credential | The provider is configured with OAuth client credentials or a platform token only — this resource accepts neither, it is legacy API-token-only | Provision a legacy Dynatrace API token with `ReadConfig`/`WriteConfig` and configure the provider with it; see § Required OAuth Scopes / API Token Permissions |
| `terraform plan` rejects a realistic `tile_type` value (e.g. `"MARKDOWN"`, `"CUSTOM_CHARTING"`, `"HOSTS"`) with a `validation` error | This module's `tile_type` enum matches the schema's literal documented six-value list, which is narrower than the provider's own example usage — a confirmed discrepancy, see § Schema notes that bite | Use one of the six currently-accepted values as a placeholder (as this README's examples do) while treating the gap as unresolved; do not hand-widen the enum without re-verifying against the live API for your provider version |
| A tile's chart renders with no data despite a `plan`/`apply` that succeeded | `series.metric`/`aggregation`/`entity_type` combination is semantically invalid for the target metric — this module does not validate metric-selector semantics, only the closed enums it documents | Verify the metric selector in the Dynatrace UI's metric browser before wiring it into `variables.tf` |
| A dashboard applies successfully but no one besides the applying credential's owner can see it | This module does not manage sharing at all — a dashboard it creates has no sharing configuration by default | Apply `terraform-dynatrace-dashboard-sharing` against this module's `id` output as `dashboard_id` |
| `plan` succeeds but `apply` fails on `dashboard_metadata.filter.management_zone.id` or `tile.filter.management_zone.id` | The referenced management-zone ID does not exist in the target environment, or belongs to a different environment than the one the provider is configured against | Confirm the ID against `terraform-dynatrace-management-zone`'s `id` output for the correct environment |
| Unsure whether to use this module or `terraform-dynatrace-json-dashboard` for a new dashboard | `dynatrace_dashboard` is filed under `subcategory: "Deprecated"` by the provider itself, in favor of the JSON-based resource | For a dashboard whose configuration this typed schema cannot fully express (see the `unknowns` discussion), or for new production dashboards where UI parity matters more than typed diffs, prefer `terraform-dynatrace-json-dashboard` |

---

## 🔗 Related Docs

- [`dynatrace_dashboard` provider resource](https://registry.terraform.io/providers/dynatrace-oss/dynatrace/latest/docs/resources/dashboard)
- [`dynatrace_json_dashboard` provider resource](https://registry.terraform.io/providers/dynatrace-oss/dynatrace/latest/docs/resources/json_dashboard) — the provider-recommended alternative
- This module's [`SCOPE.md`](./SCOPE.md)
- Sibling modules: `terraform-dynatrace-dashboard-sharing`, `terraform-dynatrace-json-dashboard`,
 `terraform-dynatrace-dashboards-general`, `terraform-dynatrace-dashboards-presets`,
 `terraform-dynatrace-dashboards-allowlist`

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
