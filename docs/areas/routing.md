<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `routing`

## Gateway

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `routing/settings` |
| Key | `gateway_item` |
| Actions | `add: addGateway`, `del: delGateway`, `get: getGateway`, `search: searchGateway`, `set: setGateway` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | `routing/settings/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-system-gateways` ("System: Gateways", `api/routing/settings/*`) |
| Minimum OPNsense | - |
| Plugin | - |

Gateways OPNsense generates for dynamic interfaces, such as `WAN_DHCP`, carry their name as `uuid` and are not items of this area. `present` and `absent` do not find them, so `present` with such a name sends an add. `state: query` finds them.

### Fields

Read from `gateway_item` in [`Gateways.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Routing/Gateways.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `disabled` | BooleanField | yes | `0` |  |
| `name` | TextField | yes |  |  |
| `descr` | DescriptionField |  |  |  |
| `interface` | InterfaceField | yes | `wan` |  |
| `ipprotocol` | OptionField | yes | `inet` | `inet`, `inet6` |
| `gateway` | TextField |  |  |  |
| `defaultgw` | BooleanField |  |  |  |
| `fargw` | BooleanField |  |  |  |
| `monitor_disable` | BooleanField | yes | `1` |  |
| `monitor_noroute` | BooleanField |  |  |  |
| `monitor_killstates` | BooleanField |  |  |  |
| `monitor_killstates_priority` | BooleanField |  |  |  |
| `monitor` | TextField |  |  |  |
| `force_down` | BooleanField |  |  |  |
| `nosync` | BooleanField |  |  |  |
| `priority` | IntegerField | yes | `255` |  |
| `weight` | IntegerField | yes | `1` |  |
| `latencylow` | IntegerField |  |  |  |
| `latencyhigh` | IntegerField |  |  |  |
| `losslow` | IntegerField |  |  |  |
| `losshigh` | IntegerField |  |  |  |
| `interval` | IntegerField |  |  |  |
| `time_period` | IntegerField |  |  |  |
| `loss_interval` | IntegerField |  |  |  |
| `data_length` | IntegerField |  |  |  |

### Examples

```yaml
- name: Add a LAN gateway
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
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
    items:
      - fields:
          name: "RT_EXAMPLE_GW"
          interface: "lan"
          gateway: "10.250.1.254"
          descr: "routerops example"

- name: Remove a gateway
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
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
    items:
      - fields:
          name: "RT_EXAMPLE_GW"
        state: "absent"
```

## Gateway group

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `routing/group_settings` |
| Key | `gateway_group` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: set` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | `routing/group_settings/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-system-gatewaygroups` ("System: Gateway Groups", `api/routing/group_settings/*`) |
| Minimum OPNsense | - |
| Plugin | - |

`item` lists the tier 1 gateways, `item2` to `item5` those of tiers 2 to 5. At least one tier needs a gateway, and the gateways must exist. OPNsense offers a new gateway only a few seconds after its apply and rejects the group until then, so retry the task. Remove a group before its gateways.

### Fields

Read from `gateway_group` in [`GatewayGroups.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Routing/GatewayGroups.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `name` | TextField | yes |  |  |
| `item2` | JsonKeyValueStoreField, multiple |  |  |  |
| `item3` | JsonKeyValueStoreField, multiple |  |  |  |
| `item4` | JsonKeyValueStoreField, multiple |  |  |  |
| `item5` | JsonKeyValueStoreField, multiple |  |  |  |
| `item` | GatewayGroupItemField, multiple |  |  |  |
| `trigger` | OptionField | yes | `down` | `down`, `downloss`, `downlatency`, `downlosslatency` |
| `poolopts` | OptionField |  |  | ``, `round-robin`, `round-robin sticky-address` |
| `descr` | DescriptionField |  |  |  |

### Examples

```yaml
- name: Add a gateway group with a failover gateway
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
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
    items:
      - fields:
          name: "RT_EXAMPLE_GROUP"
          item: ["RT_EXAMPLE_GW"]
          item2: ["RT_EXAMPLE_GW_TWO"]
          trigger: "down"
          descr: "routerops example"

- name: Remove a gateway group
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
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
    items:
      - fields:
          name: "RT_EXAMPLE_GROUP"
        state: "absent"
```
