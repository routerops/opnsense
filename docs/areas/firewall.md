<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `firewall`

## Firewall alias

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: Alias: Edit" (`page-firewall-alias-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall alias
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/alias"
      key: "alias"
      lookup: ["name"]
      separators:
        content: "\n"
      secret_fields: ["password"]
      apply: "firewall/alias/reconfigure"
  block:
    - name: Keep a host alias
      routerops.opnsense.item:
        items:
          - fields:
              name: "web_servers"
              type: "host"
              content: ["192.0.2.21", "192.0.2.22"]
              description: "Web servers"
```

More tasks for the same `block`:

```yaml
- name: Keep a port alias
  routerops.opnsense.item:
    items:
      - fields:
          name: "web_ports"
          type: "port"
          content: ["80", "443"]
          description: "Web ports"

- name: Read a built-in alias
  routerops.opnsense.item:
    return_fields: ["type"]
    items:
      - fields:
          name: "bogons"
        state: "query"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `separators` | the character between list values, where it is not a comma |
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Rules use an alias by its name. Never use `purge`, the list includes the built-in aliases. `categories` takes category UUIDs, not names. [Usage](../usage.md#refer-to-another-item) shows how to pass one.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `aliases.alias` in [`Alias.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Alias.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | AliasNameField |
| `type` | yes |  | `host`, `network`, `port`, `url`, `urltable`, `urljson`, `geoip`, `networkgroup`, `mac`, `asn`, `dynipv6host`, `authgroup`, `internal`, `external` | OptionField |
| `path_expression` | |  |  | TextField |
| `proto` | |  | `IPv4`, `IPv6` | OptionField, multiple |
| `interface` | |  |  | InterfaceField |
| `counters` | |  |  | BooleanField |
| `updatefreq` | |  |  | NumericField |
| `content` | |  |  | AliasContentField |
| `password` (secret) | |  |  | TextField |
| `username` | |  |  | TextField |
| `authtype` | |  | `Basic`, `Bearer`, `Header` | OptionField |
| `expire` | |  |  | IntegerField |
| `categories` | |  |  | ModelRelationField, multiple |
| `current_items` | |  |  | IntegerField, not stored |
| `last_updated` | |  |  | TextField, not stored |
| `eval_nomatch` | |  |  | IntegerField, not stored |
| `eval_match` | |  |  | IntegerField, not stored |
| `in_block_p` | |  |  | IntegerField, not stored |
| `in_block_b` | |  |  | IntegerField, not stored |
| `in_pass_p` | |  |  | IntegerField, not stored |
| `in_pass_b` | |  |  | IntegerField, not stored |
| `out_block_p` | |  |  | IntegerField, not stored |
| `out_block_b` | |  |  | IntegerField, not stored |
| `out_pass_p` | |  |  | IntegerField, not stored |
| `out_pass_b` | |  |  | IntegerField, not stored |
| `description` | |  |  | DescriptionField |

## Firewall alias GeoIP URL

Module: `routerops.opnsense.settings`. The API user needs the privilege "Firewall: Alias: Edit" (`page-firewall-alias-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall alias GeoIP URL
  module_defaults:
    routerops.opnsense.settings:
      path: "firewall/alias"
      key: "alias.geoip"
      apply: "firewall/alias/reconfigure"
  block:
    - name: Set the GeoIP database URL
      routerops.opnsense.settings:
        fields:
          url: "https://geoip.example.test/GeoLite2-Country-CSV.zip"
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

OPNsense downloads the country database for GeoIP aliases from `url`. A download URL containing a licence key is a secret, so add `secret_fields: [url]` to the task.

### Fields

Fields you leave out keep their value. The list comes from `geoip` in [`Alias.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Alias.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `url` |  |  | UrlField |

## Firewall category

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: Categories" (`page-firewall-categories`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall category
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/category"
      key: "category"
      lookup: ["name"]
      always_send: ["name"]
  block:
    - name: Add a category
      routerops.opnsense.item:
        items:
          - fields:
              name: "rt_example"
              color: "0088cc"
```

More tasks for the same `block`:

```yaml
- name: Remove a category
  routerops.opnsense.item:
    items:
      - fields:
          name: "rt_example"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `always_send` | fields the module sends with every update, even if they did not change |

### Good to know

New filter and NAT rules list a category in `categories` by UUID, not by name, so they keep it when it is renamed. Every update sends `name`, because OPNsense copies the name in the request into the legacy rules that use the category, even if the request has none. A category used by a rule cannot be deleted. `color` takes six hex digits without `#`.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `categories.category` in [`Category.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Category.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `name` | yes |  |  | TextField |
| `auto` | |  |  | BooleanField |
| `color` | |  |  | TextField |

## Firewall destination NAT

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: NAT: Destination NAT" (`page-firewall-nat-portforward-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall destination NAT
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/d_nat"
      key: "rule"
      lookup: ["descr"]
      actions:
        add: "addRule"
        del: "delRule"
        get: "getRule"
        search: "searchRule"
        set: "setRule"
      apply: "firewall/d_nat/apply"
  block:
    - name: Forward port 8080 on WAN to a LAN web server
      routerops.opnsense.item:
        items:
          - fields:
              interface: "wan"
              protocol: "tcp"
              destination:
                network: "wanip"
                port: "8080"
              target: "10.250.1.50"
              local-port: "80"
              descr: "routerops example web"
```

More tasks for the same `block`:

```yaml
- name: Remove a port forward
  routerops.opnsense.item:
    items:
      - fields:
          descr: "routerops example web"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`category` takes category names. `categories` is read-only here, OPNsense fills it from `category`.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `rule` in [`DNat.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/DNat.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `sequence` | | next free number |  | DNatSequenceField |
| `disabled` | |  |  | BooleanField |
| `nordr` | |  |  | BooleanField |
| `interface` | |  |  | InterfaceField, multiple |
| `ipprotocol` | |  | `inet`, `inet6`, `inet46` | OptionField |
| `protocol` | |  |  | ProtocolField |
| `source.network` | |  |  | NetworkMappedField |
| `source.address` | |  |  | NetworkMappedField, not stored |
| `source.port` | |  |  | PortMappedField |
| `source.not` | |  |  | BooleanField |
| `destination.network` | |  |  | NetworkMappedField |
| `destination.address` | |  |  | NetworkMappedField, not stored |
| `destination.port` | |  |  | PortMappedField |
| `destination.not` | |  |  | BooleanField |
| `target` | |  |  | NetworkAliasField |
| `local-port` | |  |  | PortField |
| `poolopts` | |  | `round-robin`, `round-robin sticky-address`, `random`, `random sticky-address`, `source-hash`, `bitmask` | OptionField |
| `log` | |  |  | BooleanField |
| `category` | |  |  | CategoryField, multiple |
| `categories` | |  |  | CategoryMapField, not stored |
| `descr` | yes |  |  | DescriptionField |
| `tag` | |  |  | StrictTextField |
| `tagged` | |  |  | StrictTextField |
| `nosync` | |  |  | BooleanField |
| `natreflection` | |  | `purenat`, `disable` | OptionField |
| `pass` | |  | `pass`, `rule` | OptionField |
| `audit` | |  |  | JsonAuditField |
| `associated-rule-id` | |  |  | DNatAssociatedRuleField |
| `created` | |  |  | JsonAuditField, not stored |

## Firewall filter rule

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: Rules [new]" (`page-filter-api`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall filter rule
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/filter"
      key: "rule"
      lookup: ["description"]
      actions:
        add: "addRule"
        del: "delRule"
        get: "getRule"
        search: "searchRule"
        set: "setRule"
      apply: "firewall/filter/apply"
  block:
    - name: Allow HTTPS to the firewall from LAN
      routerops.opnsense.item:
        items:
          - fields:
              interface: "lan"
              protocol: "TCP"
              source_net: "lan"
              destination_net: "(self)"
              destination_port: "443"
              description: "routerops example https"
```

More tasks for the same `block`:

```yaml
- name: Block a host on LAN
  routerops.opnsense.item:
    items:
      - fields:
          action: "block"
          source_net: "10.250.1.99"
          description: "routerops example block"

- name: Remove a filter rule
  routerops.opnsense.item:
    items:
      - fields:
          description: "routerops example block"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `description`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`source_net` and `destination_net` also take the name of an alias. Add the alias in an earlier task. `categories` takes category UUIDs, not names. [Usage](../usage.md#refer-to-another-item) shows how to pass one.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `rules.rule` in [`Filter.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Filter.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `statetype` | | `keep` | `keep`, `sloppy`, `modulate`, `synproxy`, `none` | OptionField |
| `state-policy` | |  | `if-bound`, `floating` | OptionField |
| `sequence` | | `1` |  | FilterSequenceField |
| `sort_order` | |  |  | TextField, not stored |
| `prio_group` | |  |  | TextField, not stored |
| `action` | | `pass` | `pass`, `block`, `reject` | OptionField |
| `quick` | | `1` |  | BooleanField |
| `interfacenot` | | `0` |  | BooleanField |
| `interface` | |  |  | InterfaceField, multiple |
| `received-on-not` | | `0` |  | BooleanField |
| `received-on` | |  |  | InterfaceField, multiple |
| `direction` | | `in` | `in`, `out`, `any` | OptionField |
| `ipprotocol` | | `inet` | `inet`, `inet6`, `inet46` | OptionField |
| `protocol` | | `any` |  | ProtocolField |
| `icmptype` | |  | `echoreq`, `echorep`, `unreach`, `redir`, `routeradv`, `routersol`, `timex`, `paramprob`, `timereq`, `timerep`, `photuris`, `squench`, `althost`, `inforeq`, `inforep`, `maskreq`, `maskrep`, `trace`, `dataconv`, `mobredir`, `ipv6-where`, `ipv6-here`, `mobregreq`, `mobregrep`, `skip` | OptionField, multiple |
| `icmp6type` | |  | `1`, `2`, `3`, `4`, `128`, `129`, `130`, `131`, `132`, `133`, `134`, `135`, `136`, `137`, `138`, `139`, `140`, `200`, `201` | OptionField, multiple |
| `source_net` | | `any` |  | NetworkAliasField, multiple |
| `source_not` | | `0` |  | BooleanField |
| `source_port` | |  |  | PortField |
| `destination_net` | | `any` |  | NetworkAliasField, multiple |
| `destination_not` | | `0` |  | BooleanField |
| `destination_port` | |  |  | PortField |
| `divert-to` | |  |  | JsonKeyValueStoreField |
| `gateway` | |  |  | JsonKeyValueStoreField |
| `replyto` | |  |  | JsonKeyValueStoreField |
| `disablereplyto` | | `0` |  | BooleanField |
| `log` | | `0` |  | BooleanField |
| `allowopts` | | `0` |  | BooleanField |
| `nosync` | | `0` |  | BooleanField |
| `nopfsync` | | `0` |  | BooleanField |
| `statetimeout` | |  |  | IntegerField |
| `udp-first` | |  |  | IntegerField |
| `udp-multiple` | |  |  | IntegerField |
| `udp-single` | |  |  | IntegerField |
| `max-src-nodes` | |  |  | IntegerField |
| `max-src-states` | |  |  | IntegerField |
| `max-src-conn` | |  |  | IntegerField |
| `max` | |  |  | IntegerField |
| `max-src-conn-rate` | |  |  | IntegerField |
| `max-src-conn-rates` | |  |  | IntegerField |
| `max-pkt-rate-number` | |  |  | IntegerField |
| `max-pkt-rate-seconds` | |  |  | IntegerField |
| `overload` | |  |  | ModelRelationField |
| `adaptivestart` | |  |  | IntegerField |
| `adaptiveend` | |  |  | IntegerField |
| `prio` | |  | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `set-prio` | |  | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `set-prio-low` | |  | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `tag` | |  |  | StrictTextField |
| `tagged` | |  |  | StrictTextField |
| `tcpflags1` | |  | `syn`, `ack`, `fin`, `rst`, `psh`, `urg`, `ece`, `cwr` | OptionField, multiple |
| `tcpflags2` | |  | `syn`, `ack`, `fin`, `rst`, `psh`, `urg`, `ece`, `cwr` | OptionField, multiple |
| `tcpflags_any` | |  |  | BooleanField |
| `categories` | |  |  | ModelRelationField, multiple |
| `sched` | |  |  | ScheduleField |
| `tos` | |  |  | TosField |
| `shaper1` | |  |  | ModelRelationField |
| `shaper2` | |  |  | ModelRelationField |
| `description` | yes |  |  | DescriptionField |
| `audit` | |  |  | JsonAuditField |

## Interface group

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: Groups" (`page-interfaces-groups-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Interface group
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/group"
      key: "group"
      lookup: ["ifname"]
      always_send: ["ifname"]
      apply: "firewall/group/reconfigure"
  block:
    - name: Add an interface group
      routerops.opnsense.item:
        items:
          - fields:
              ifname: "rtexample"
              members: ["lan"]
              sequence: 10
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove an interface group
  routerops.opnsense.item:
    items:
      - fields:
          ifname: "rtexample"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `ifname`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `always_send` | fields the module sends with every update, even if they did not change |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Every update sends `ifname`, because OPNsense renames the group in all rules when the name in the request differs, even if the request has none. `ifname` takes up to 15 letters, digits and underscores and must not start or end with a digit. `members` takes interface keys such as `lan` and needs at least one. The built-in groups `enc0`, `openvpn` and `wireguard` use their name as `uuid` and are not items of this area. `present` and `absent` do not find them, but `state: query` does.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `ifgroupentry` in [`Group.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Group.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `ifname` | yes |  |  | GroupNameField |
| `members` | yes |  |  | InterfaceField, multiple |
| `nogroup` | |  |  | BooleanField |
| `sequence` | | `0` |  | IntegerField |
| `descr` | |  |  | DescriptionField |

## Firewall NPT

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: NAT: NPTv6" (`page-firewall-nat-npt`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall NPT
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/npt"
      key: "rule"
      lookup: ["description"]
      actions:
        add: "addRule"
        del: "delRule"
        get: "getRule"
        search: "searchRule"
        set: "setRule"
      apply: "firewall/npt/apply"
  block:
    - name: Add an NPT rule
      routerops.opnsense.item:
        items:
          - fields:
              interface: "lan"
              source_net: "2001:db8:120::/48"
              destination_net: "2001:db8:121::/48"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove an NPT rule
  routerops.opnsense.item:
    items:
      - fields:
          description: "routerops example"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `description`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`source_net` and `destination_net` need the same prefix length. Omit `destination_net` only with `trackif`. OPNsense stores a prefix as written, so a different notation of the same prefix counts as a change. `categories` takes category UUIDs, not names. [Usage](../usage.md#refer-to-another-item) shows how to pass one.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `npt.rule` in [`Filter.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Filter.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `log` | | `0` |  | BooleanField |
| `sequence` | | `1` |  | FilterSequenceField |
| `sort_order` | |  |  | TextField, not stored |
| `prio_group` | |  |  | TextField, not stored |
| `interface` | | `lan` |  | InterfaceField |
| `source_net` | yes |  |  | NetworkField |
| `destination_net` | |  |  | NetworkField |
| `trackif` | |  |  | InterfaceField |
| `categories` | |  |  | ModelRelationField, multiple |
| `description` | yes |  |  | DescriptionField |
| `audit` | |  |  | JsonAuditField |

## Firewall one-to-one NAT

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: NAT: 1:1" (`page-firewall-nat-1-1-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall one-to-one NAT
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/one_to_one"
      key: "rule"
      lookup: ["description"]
      actions:
        add: "addRule"
        del: "delRule"
        get: "getRule"
        search: "searchRule"
        set: "setRule"
      apply: "firewall/one_to_one/apply"
  block:
    - name: Map a LAN host to a WAN address
      routerops.opnsense.item:
        items:
          - fields:
              source_net: "10.250.1.50"
              external: "10.250.0.50"
              description: "routerops example one"
```

More tasks for the same `block`:

```yaml
- name: Keep only the listed one-to-one rules
  routerops.opnsense.item:
    purge: true
    items:
      - fields:
          source_net: "10.250.1.50"
          external: "10.250.0.50"
          description: "routerops example one"
      - fields:
          source_net: "10.250.1.51"
          external: "10.250.0.51"
          description: "routerops example two"

- name: Remove a one-to-one rule
  routerops.opnsense.item:
    items:
      - fields:
          description: "routerops example two"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `description`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`categories` takes category UUIDs, not names. [Usage](../usage.md#refer-to-another-item) shows how to pass one.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `onetoone.rule` in [`Filter.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Filter.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `log` | | `0` |  | BooleanField |
| `sequence` | | `1` |  | FilterSequenceField |
| `sort_order` | |  |  | TextField, not stored |
| `prio_group` | |  |  | TextField, not stored |
| `interface` | | `wan` |  | InterfaceField |
| `type` | | `binat` | `binat`, `nat` | OptionField |
| `source_net` | yes |  |  | NetworkAliasField |
| `source_not` | | `0` |  | BooleanField |
| `destination_net` | | `any` |  | NetworkAliasField |
| `destination_not` | | `0` |  | BooleanField |
| `external` | yes |  |  | NetworkField |
| `natreflection` | |  | ``, `enable`, `disable` | OptionField |
| `categories` | |  |  | ModelRelationField, multiple |
| `description` | yes |  |  | DescriptionField |
| `audit` | |  |  | JsonAuditField |

## Firewall source NAT rule

Module: `routerops.opnsense.item`. The API user needs the privilege "Firewall: NAT: Source NAT" (`page-filter-snat-api`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall source NAT rule
  module_defaults:
    routerops.opnsense.item:
      path: "firewall/source_nat"
      key: "rule"
      lookup: ["description"]
      actions:
        add: "addRule"
        del: "delRule"
        get: "getRule"
        search: "searchRule"
        set: "setRule"
      apply: "firewall/source_nat/apply"
  block:
    - name: Translate a LAN subnet on WAN
      routerops.opnsense.item:
        items:
          - fields:
              interface: "wan"
              source_net: "10.250.1.0/24"
              description: "routerops example lan"
```

More tasks for the same `block`:

```yaml
- name: Remove a source NAT rule
  routerops.opnsense.item:
    items:
      - fields:
          description: "routerops example lan"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `description`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

OPNsense lists source NAT rules only in the outbound NAT mode `hybrid` or `advanced` (default `automatic`). Set the mode with the outbound NAT mode entry first, or every run adds a duplicate rule and `absent` finds nothing. `categories` takes category UUIDs, not names. [Usage](../usage.md#refer-to-another-item) shows how to pass one.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `snatrules.rule` in [`Filter.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Filter.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `nonat` | | `0` |  | BooleanField |
| `nosync` | | `0` |  | BooleanField |
| `sequence` | | `1` |  | FilterSequenceField |
| `sort_order` | |  |  | TextField, not stored |
| `prio_group` | |  |  | TextField, not stored |
| `interface` | yes |  |  | InterfaceField |
| `ipprotocol` | | `inet` | `inet`, `inet6` | OptionField |
| `protocol` | | `any` |  | ProtocolField |
| `source_net` | | `any` |  | NetworkAliasField |
| `source_not` | | `0` |  | BooleanField |
| `source_port` | |  |  | PortField |
| `destination_net` | | `any` |  | NetworkAliasField |
| `destination_not` | | `0` |  | BooleanField |
| `destination_port` | |  |  | PortField |
| `target` | |  |  | NetworkAliasField |
| `target_port` | |  |  | PortField |
| `poolopts` | |  | `round-robin`, `round-robin sticky-address`, `random`, `random sticky-address`, `source-hash`, `bitmask` | OptionField |
| `poolopts_sourcehashkey` | |  |  | StrictTextField |
| `staticnatport` | |  |  | BooleanField |
| `log` | | `0` |  | BooleanField |
| `categories` | |  |  | ModelRelationField, multiple |
| `tag` | |  |  | StrictTextField |
| `tagged` | |  |  | StrictTextField |
| `endpoint-independent` | |  |  | BooleanField |
| `description` | yes |  |  | DescriptionField |
| `audit` | |  |  | JsonAuditField |

## Firewall outbound NAT mode

Module: `routerops.opnsense.settings`. The API user needs the privilege "Firewall: NAT: Source NAT" (`page-filter-snat-api`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Firewall outbound NAT mode
  module_defaults:
    routerops.opnsense.settings:
      path: "firewall/source_nat"
      key: "filter.general"
      apply: "firewall/source_nat/apply"
  block:
    - name: Use hybrid outbound NAT
      routerops.opnsense.settings:
        fields:
          snat_mode: "hybrid"
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Fields

Fields you leave out keep their value. The list comes from `general` in [`Filter.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/Filter.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `snat_mode` | `automatic` | `automatic`, `hybrid`, `advanced`, `disabled` | SNatModeField, not stored |
