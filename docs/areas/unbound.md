<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `unbound`

## ACL

Module: `routerops.opnsense.item`, preset: `unbound_acl`. The API user needs the privilege "Services: Unbound" (`page-services-unbound`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Allow a network
  routerops.opnsense.item:
    preset: unbound_acl
    items:
      - fields:
          name: "routerops_example"
          action: "allow"
          networks: ["10.250.72.0/24"]
          description: "routerops example"

- name: Remove an ACL
  routerops.opnsense.item:
    preset: unbound_acl
    items:
      - fields:
          name: "routerops_example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Every apply restarts Unbound.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `acls.acl` in [`Unbound.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/Unbound.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | StrictTextField |
| `action` | | `allow` | `allow`, `deny`, `refuse`, `allow_snoop`, `deny_non_local`, `refuse_non_local` | OptionField |
| `networks` | yes |  |  | NetworkField, multiple |
| `description` | |  |  | DescriptionField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `unbound/settings` | the API controller |
| `key` | `acl` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `searchAcl`, get: `getAcl`, add: `addAcl`, set: `setAcl`, del: `delAcl` | the API action names |
| `apply` | `unbound/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## Query forward

Module: `routerops.opnsense.item`, preset: `unbound_forward`. The API user needs the privilege "Services: Unbound" (`page-services-unbound`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Forward a domain
  routerops.opnsense.item:
    preset: unbound_forward
    items:
      - fields:
          domain: "routerops.test"
          server: "10.250.1.53"
          description: "routerops example"

- name: Remove a forward
  routerops.opnsense.item:
    preset: unbound_forward
    items:
      - fields:
          domain: "routerops.test"
          server: "10.250.1.53"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `domain`, `server`. The combination must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Forward and DNS over TLS items share one list. The action name sets `type` and overwrites a sent one, so never send it, or every run shows a change. An empty `domain` forwards every query. Every apply restarts Unbound.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `dots.dot` in [`Unbound.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/Unbound.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `type` | | `dot` | `dot`, `forward` | OptionField |
| `domain` | yes |  |  | HostnameField |
| `server` | yes |  |  | NetworkField |
| `port` | |  |  | PortField |
| `verify` | |  |  | HostnameField |
| `forward_tcp_upstream` | | `0` |  | BooleanField |
| `forward_first` | | `0` |  | BooleanField |
| `description` | |  |  | DescriptionField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `unbound/settings` | the API controller |
| `key` | `dot` | the name under which its answers hold the data |
| `lookup` | `domain`, `server` | how the module finds an existing item |
| `actions` | search: `searchForward`, get: `getForward`, add: `addForward`, set: `setForward`, del: `delForward` | the API action names |
| `apply` | `unbound/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## Unbound general

Module: `routerops.opnsense.settings`, preset: `unbound_general`. The API user needs the privilege "Services: Unbound" (`page-services-unbound`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Enable TXT records for host overrides
  routerops.opnsense.settings:
    preset: unbound_general
    fields:
      txtsupport: true
```

Put your own values under `fields`, and list only the fields you want to manage.

### Good to know

Every apply restarts Unbound, so DNS stops answering for a moment. Saving a change to `enabled` or `port` fails while another service uses the port.

### Fields

Fields you leave out keep their value. The list comes from `general` in [`Unbound.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/Unbound.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enabled` | `0` |  | BooleanField |
| `port` | `53` |  | PortField |
| `stats` |  |  | BooleanField |
| `active_interface` |  |  | UnboundInterfaceField, multiple |
| `dnssec` |  |  | BooleanField |
| `dns64` |  |  | BooleanField |
| `dns64prefix` |  |  | NetworkField |
| `noarecords` |  |  | BooleanField |
| `regdhcp` |  |  | BooleanField |
| `regdhcpdomain` |  |  | TextField |
| `regdhcpstatic` |  |  | BooleanField |
| `noreglladdr6` |  |  | BooleanField |
| `noregrecords` |  |  | BooleanField |
| `txtsupport` |  |  | BooleanField |
| `cacheflush` |  |  | BooleanField |
| `safesearch_providers` |  | `google`, `duckduckgo`, `bing`, `youtube`, `pixabay`, `ecosia` | OptionField, multiple |
| `local_zone_type` | `transparent` | `transparent`, `always_nxdomain`, `always_refuse`, `always_transparent`, `deny`, `inform`, `inform_deny`, `nodefault`, `refuse`, `static`, `typetransparent` | OptionField |
| `outgoing_interface` |  |  | UnboundInterfaceField, multiple |
| `enable_wpad` |  |  | BooleanField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `unbound/settings` | the API controller |
| `key` | `unbound.general` | the name under which its answers hold the data |
| `apply` | `unbound/service/reconfigureGeneral` | the API call that applies the change. The module calls it once, and only after it changed something |

## Host alias

Module: `routerops.opnsense.item`, preset: `unbound_host_alias`. The API user needs the privilege "Services: Unbound" (`page-services-unbound`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add an alias for the example host
  routerops.opnsense.item:
    preset: unbound_host_alias
    items:
      - fields:
          host: "HOST_OVERRIDE_UUID"
          hostname: "rt-example-alias"
          domain: ""
          description: "routerops example"

- name: Remove the alias
  routerops.opnsense.item:
    preset: unbound_host_alias
    items:
      - fields:
          host: "HOST_OVERRIDE_UUID"
          hostname: "rt-example-alias"
          domain: ""
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `host`, `hostname`, `domain`. The combination must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

`host` is the uuid of a host override. Register it from the host override's outcome. The lookup includes `domain`, because an alias may set only a domain. Send `domain: ""` to take the host's domain. The lookup needs the field. In the examples, replace `HOST_OVERRIDE_UUID` with the `uuid` the example in the Host override section returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `aliases.alias` in [`Unbound.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/Unbound.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `host` | yes |  |  | ModelRelationField |
| `hostname` | yes |  |  | HostnameField |
| `domain` | yes |  |  | TextField |
| `description` | |  |  | DescriptionField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `unbound/settings` | the API controller |
| `key` | `alias` | the name under which its answers hold the data |
| `lookup` | `host`, `hostname`, `domain` | how the module finds an existing item |
| `actions` | search: `searchHostAlias`, get: `getHostAlias`, add: `addHostAlias`, set: `setHostAlias`, del: `delHostAlias` | the API action names |
| `apply` | `unbound/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## Host override

Module: `routerops.opnsense.item`, preset: `unbound_host_override`. The API user needs the privilege "Services: Unbound" (`page-services-unbound`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a host override
  routerops.opnsense.item:
    preset: unbound_host_override
    items:
      - fields:
          hostname: "rt-example"
          domain: "routerops.test"
          rr: "A"
          server: "10.250.1.30"
          description: "routerops example"

- name: Remove a host override
  routerops.opnsense.item:
    preset: unbound_host_override
    items:
      - fields:
          hostname: "rt-example"
          domain: "routerops.test"
          rr: "A"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `hostname`, `domain`, `rr`. The combination must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Do not send `aliases`, because OPNsense adds and deletes alias items from it. Manage aliases with the host alias area. The lookup includes `rr`, so an A and an AAAA record for one name are two items. Deleting a host override also deletes its aliases. Every apply restarts Unbound.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `hosts.host` in [`Unbound.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/Unbound.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `hostname` | yes |  |  | HostnameField |
| `domain` | yes |  |  | TextField |
| `rr` | yes | `A` | `A`, `AAAA`, `MX`, `TXT` | OptionField |
| `mxprio` | |  |  | IntegerField |
| `mx` | |  |  | HostnameField |
| `ttl` | |  |  | IntegerField |
| `server` | |  |  | NetworkField |
| `txtdata` | |  |  | DescriptionField |
| `addptr` | | `1` |  | BooleanField |
| `aliases` | |  |  | AliasReflector, not stored |
| `description` | |  |  | DescriptionField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `unbound/settings` | the API controller |
| `key` | `host` | the name under which its answers hold the data |
| `lookup` | `hostname`, `domain`, `rr` | how the module finds an existing item |
| `actions` | search: `searchHostOverride`, get: `getHostOverride`, add: `addHostOverride`, set: `setHostOverride`, del: `delHostOverride` | the API action names |
| `apply` | `unbound/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
