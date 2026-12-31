<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `routes`

## Static route

Module: `routerops.opnsense.item`, preset: `routes_static_route`. The API user needs the privilege "System: Static Routes" (`page-system-staticroutes`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Route a remote network through a LAN gateway
  routerops.opnsense.item:
    preset: routes_static_route
    items:
      - fields:
          network: "10.99.0.0/24"
          gateway: "RT_EXAMPLE_GW"
          descr: "routerops example"

- name: Keep only the listed static routes
  routerops.opnsense.item:
    preset: routes_static_route
    purge: true
    items:
      - fields:
          network: "10.99.0.0/24"
          gateway: "RT_EXAMPLE_GW"
          descr: "routerops example"
      - fields:
          network: "10.99.1.0/24"
          gateway: "RT_EXAMPLE_GW"
          descr: "routerops example"

- name: Remove a static route
  routerops.opnsense.item:
    preset: routes_static_route
    items:
      - fields:
          network: "10.99.1.0/24"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `network`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

The gateway a route names must exist before the route. OPNsense caches its gateway list for 20 seconds, so a route sent right after a new gateway can fail validation.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `route` in [`Route.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Routes/Route.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `network` | yes |  |  | NetworkField |
| `gateway` | yes |  |  | JsonKeyValueStoreField |
| `descr` | |  |  | DescriptionField |
| `enabled` | | `1` |  | BooleanField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `routes/routes` | the API controller |
| `key` | `route` | the name under which its answers hold the data |
| `lookup` | `network` | how the module finds an existing item |
| `actions` | search: `searchroute`, get: `getroute`, add: `addroute`, set: `setroute`, del: `delroute` | the API action names |
| `apply` | `routes/routes/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
