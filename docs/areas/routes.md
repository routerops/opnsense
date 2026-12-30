<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `routes`

## Static route

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Static Routes" (`page-system-staticroutes`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Static route
  module_defaults:
    routerops.opnsense.item:
      path: "routes/routes"
      key: "route"
      lookup: ["network"]
      actions:
        add: "addroute"
        del: "delroute"
        get: "getroute"
        search: "searchroute"
        set: "setroute"
      apply: "routes/routes/reconfigure"
  block:
    - name: Route a remote network through a LAN gateway
      routerops.opnsense.item:
        items:
          - fields:
              network: "10.99.0.0/24"
              gateway: "RT_EXAMPLE_GW"
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Keep only the listed static routes
  routerops.opnsense.item:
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
    items:
      - fields:
          network: "10.99.1.0/24"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `network`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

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
