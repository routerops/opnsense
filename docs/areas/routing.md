<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `routing`

## Gateway

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Gateways" (`page-system-gateways`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Gateway
  module_defaults:
    routerops.opnsense.item:
      path: "routing/settings"
      key: "gateway_item"
      lookup: ["name"]
      actions:
        add: "addGateway"
        del: "delGateway"
        get: "getGateway"
        search: "searchGateway"
        set: "setGateway"
      apply: "routing/settings/reconfigure"
  block:
    - name: Add a LAN gateway
      routerops.opnsense.item:
        items:
          - fields:
              name: "RT_EXAMPLE_GW"
              interface: "lan"
              gateway: "10.250.1.254"
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a gateway
  routerops.opnsense.item:
    items:
      - fields:
          name: "RT_EXAMPLE_GW"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Gateways OPNsense generates for dynamic interfaces, such as `WAN_DHCP`, carry their name as `uuid` and are not items of this area. `present` and `absent` do not find them, so `present` with such a name sends an add. `state: query` finds them.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `gateway_item` in [`Gateways.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Routing/Gateways.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `disabled` | | `0` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `descr` | |  |  | DescriptionField |
| `interface` | | `wan` |  | InterfaceField |
| `ipprotocol` | | `inet` | `inet`, `inet6` | OptionField |
| `gateway` | |  |  | TextField |
| `defaultgw` | |  |  | BooleanField |
| `fargw` | |  |  | BooleanField |
| `monitor_disable` | | `1` |  | BooleanField |
| `monitor_noroute` | |  |  | BooleanField |
| `monitor_killstates` | |  |  | BooleanField |
| `monitor_killstates_priority` | |  |  | BooleanField |
| `monitor` | |  |  | TextField |
| `force_down` | |  |  | BooleanField |
| `nosync` | |  |  | BooleanField |
| `priority` | | `255` |  | IntegerField |
| `weight` | | `1` |  | IntegerField |
| `latencylow` | |  |  | IntegerField |
| `latencyhigh` | |  |  | IntegerField |
| `losslow` | |  |  | IntegerField |
| `losshigh` | |  |  | IntegerField |
| `interval` | |  |  | IntegerField |
| `time_period` | |  |  | IntegerField |
| `loss_interval` | |  |  | IntegerField |
| `data_length` | |  |  | IntegerField |

## Gateway group

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Gateway Groups" (`page-system-gatewaygroups`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Gateway group
  module_defaults:
    routerops.opnsense.item:
      path: "routing/group_settings"
      key: "gateway_group"
      lookup: ["name"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
      apply: "routing/group_settings/reconfigure"
  block:
    - name: Add a gateway group with a failover gateway
      routerops.opnsense.item:
        items:
          - fields:
              name: "RT_EXAMPLE_GROUP"
              item: ["RT_EXAMPLE_GW"]
              item2: ["RT_EXAMPLE_GW_TWO"]
              trigger: "down"
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a gateway group
  routerops.opnsense.item:
    items:
      - fields:
          name: "RT_EXAMPLE_GROUP"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`item` lists the tier 1 gateways, `item2` to `item5` those of tiers 2 to 5. At least one tier needs a gateway, and the gateways must exist. OPNsense offers a new gateway only a few seconds after its apply and rejects the group until then, so retry the task. Remove a group before its gateways.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `gateway_group` in [`GatewayGroups.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Routing/GatewayGroups.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `name` | yes |  |  | TextField |
| `item2` | |  |  | JsonKeyValueStoreField, multiple |
| `item3` | |  |  | JsonKeyValueStoreField, multiple |
| `item4` | |  |  | JsonKeyValueStoreField, multiple |
| `item5` | |  |  | JsonKeyValueStoreField, multiple |
| `item` | |  |  | GatewayGroupItemField, multiple |
| `trigger` | | `down` | `down`, `downloss`, `downlatency`, `downlosslatency` | OptionField |
| `poolopts` | |  | ``, `round-robin`, `round-robin sticky-address` | OptionField |
| `descr` | |  |  | DescriptionField |
