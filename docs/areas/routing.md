<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `routing`

## Gateway

Module: `routerops.opnsense.item`, preset: `routing_gateway`. The API user needs the privilege "System: Gateways" (`page-system-gateways`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a LAN gateway
  routerops.opnsense.item:
    preset: routing_gateway
    items:
      - fields:
          name: "RT_EXAMPLE_GW"
          interface: "lan"
          gateway: "10.250.1.254"
          descr: "routerops example"

- name: Remove a gateway
  routerops.opnsense.item:
    preset: routing_gateway
    items:
      - fields:
          name: "RT_EXAMPLE_GW"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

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

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `routing/settings` | the API controller |
| `key` | `gateway_item` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `searchGateway`, get: `getGateway`, add: `addGateway`, set: `setGateway`, del: `delGateway` | the API action names |
| `apply` | `routing/settings/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## Gateway group

Module: `routerops.opnsense.item`, preset: `routing_gateway_group`. The API user needs the privilege "System: Gateway Groups" (`page-system-gatewaygroups`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a gateway group with a failover gateway
  routerops.opnsense.item:
    preset: routing_gateway_group
    items:
      - fields:
          name: "RT_EXAMPLE_GROUP"
          item: ["RT_EXAMPLE_GW"]
          item2: ["RT_EXAMPLE_GW_TWO"]
          trigger: "down"
          descr: "routerops example"

- name: Remove a gateway group
  routerops.opnsense.item:
    preset: routing_gateway_group
    items:
      - fields:
          name: "RT_EXAMPLE_GROUP"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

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

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `routing/group_settings` | the API controller |
| `key` | `gateway_group` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `set`, del: `del` | the API action names |
| `apply` | `routing/group_settings/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
