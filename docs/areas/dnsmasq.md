<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `dnsmasq`

## Dnsmasq domain override

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: Dnsmasq DNS/DHCP: Settings" (`page-services-dnsforwarder`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Dnsmasq domain override
  module_defaults:
    routerops.opnsense.item:
      path: "dnsmasq/settings"
      key: "domainoverride"
      lookup: ["domain", "ip", "ipset"]
      actions:
        add: "addDomain"
        del: "delDomain"
        get: "getDomain"
        search: "searchDomain"
        set: "setDomain"
      apply: "dnsmasq/service/reconfigure"
  block:
    - name: Send a domain to another server
      routerops.opnsense.item:
        items:
          - fields:
              domain: "example.routerops.test"
              ip: "10.250.1.53"
              ipset: ""
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a domain override
  routerops.opnsense.item:
    items:
      - fields:
          domain: "example.routerops.test"
          ip: "10.250.1.53"
          ipset: ""
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `domain`, `ip`, `ipset`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

The lookup includes `ip` and `ipset`, so one domain can go to several servers or feed several aliases. Send the unused one as `""`. With `ip` and `ipset` empty, Dnsmasq answers the domain from its hosts and leases only and never forwards it. With only `ipset` set, Dnsmasq forwards the domain as usual and adds its addresses to the alias. `!` is stored as empty and shows a change on every run. Every apply also reloads the firewall rules.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `domainoverrides` in [`Dnsmasq.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/Dnsmasq.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `sequence` | | `1` |  | AutoNumberField |
| `domain` | yes |  |  | HostnameField |
| `ipset` | yes |  |  | ModelRelationField |
| `srcip` | |  |  | NetworkField |
| `port` | |  |  | PortField |
| `ip` | yes |  |  | DomainIPField |
| `descr` | |  |  | TextField |

## Dnsmasq general

Module: `routerops.opnsense.settings`. The API user needs the privilege "Services: Dnsmasq DNS/DHCP: Settings" (`page-services-dnsforwarder`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Dnsmasq general
  module_defaults:
    routerops.opnsense.settings:
      path: "dnsmasq/settings"
      key: "dnsmasq"
      apply: "dnsmasq/service/reconfigure"
  block:
    - name: Raise the lease limit
      routerops.opnsense.settings:
        fields:
          dhcp:
            lease_max: 2000
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Unbound holds port 53, and OPNsense runs Dnsmasq on port 53053 by default. Moving Dnsmasq onto a port another DNS service uses fails on save. Send `port: 0` to run Dnsmasq for DHCP only. Every apply also reloads the firewall rules.

### Fields

Fields you leave out keep their value. The list comes from [`Dnsmasq.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/Dnsmasq.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enable` |  |  | BooleanField |
| `regdhcp` |  |  | BooleanField |
| `regdhcpstatic` |  |  | BooleanField |
| `dhcpfirst` |  |  | BooleanField |
| `strict_order` |  |  | BooleanField |
| `domain_needed` |  |  | BooleanField |
| `no_private_reverse` |  |  | BooleanField |
| `no_resolv` |  |  | BooleanField |
| `log_queries` |  |  | BooleanField |
| `no_hosts` |  |  | BooleanField |
| `expand_hosts` |  |  | BooleanField |
| `strictbind` |  |  | BooleanField |
| `dnssec` |  |  | BooleanField |
| `regdhcpdomain` |  |  | HostnameField |
| `interface` |  |  | InterfaceField, multiple |
| `port` |  |  | IntegerField |
| `dns_port` |  |  | IntegerField, not stored |
| `dns_forward_max` |  |  | IntegerField |
| `cache_size` |  |  | IntegerField |
| `local_ttl` |  |  | IntegerField |
| `add_mac` |  | `standard`, `base64`, `text` | OptionField |
| `add_subnet` |  |  | BooleanField |
| `strip_subnet` |  |  | BooleanField |
| `dhcp.no_interface` |  |  | InterfaceField, multiple |
| `dhcp.fqdn` | `1` |  | BooleanField |
| `dhcp.domain` |  |  | HostnameField |
| `dhcp.local` | `1` |  | BooleanField |
| `dhcp.lease_max` |  |  | IntegerField |
| `dhcp.authoritative` |  |  | BooleanField |
| `dhcp.default_fw_rules` | `1` |  | BooleanField |
| `dhcp.reply_delay` |  |  | IntegerField |
| `dhcp.enable_ra` |  |  | BooleanField |
| `dhcp.host_ping` | `1` |  | BooleanField |
| `dhcp.nosync` |  |  | BooleanField |
| `dhcp.log_dhcp` |  |  | BooleanField |
| `dhcp.log_quiet` |  |  | BooleanField |
| `no_ident` | `1` |  | BooleanField |

## Dnsmasq host

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: Dnsmasq DNS/DHCP: Settings" (`page-services-dnsforwarder`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Dnsmasq host
  module_defaults:
    routerops.opnsense.item:
      path: "dnsmasq/settings"
      key: "host"
      lookup: ["host", "domain"]
      actions:
        add: "addHost"
        del: "delHost"
        get: "getHost"
        search: "searchHost"
        set: "setHost"
      apply: "dnsmasq/service/reconfigure"
  block:
    - name: Add a Dnsmasq host
      routerops.opnsense.item:
        items:
          - fields:
              host: "printer"
              domain: "example.test"
              ip: "192.0.2.10"
```

More tasks for the same `block`:

```yaml
- name: Keep only the listed Dnsmasq hosts
  routerops.opnsense.item:
    purge: true
    items:
      - fields:
          host: "printer"
          domain: "example.test"
          ip: "192.0.2.10"
      - fields:
          host: "scanner"
          domain: "example.test"
          ip: "192.0.2.11"

- name: Remove a Dnsmasq host
  routerops.opnsense.item:
    items:
      - fields:
          host: "scanner"
          domain: "example.test"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `host`, `domain`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `hosts` in [`Dnsmasq.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/Dnsmasq.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `host` | yes |  |  | HostnameField |
| `domain` | yes |  |  | HostnameField |
| `local` | |  |  | BooleanField |
| `ip` | |  |  | NetworkField |
| `cnames` | |  |  | HostnameField |
| `client_id` | |  |  | TextField |
| `hwaddr` | |  |  | MacAddressField |
| `lease_time` | |  |  | IntegerField |
| `ignore` | |  |  | BooleanField |
| `set_tag` | |  |  | ModelRelationField |
| `descr` | |  |  | TextField |
| `comments` | |  |  | TextField |
| `aliases` | |  |  | HostnameField |

## Dnsmasq DHCP option

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: Dnsmasq DNS/DHCP: Settings" (`page-services-dnsforwarder`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Dnsmasq DHCP option
  module_defaults:
    routerops.opnsense.item:
      path: "dnsmasq/settings"
      key: "option"
      lookup: ["description"]
      actions:
        add: "addOption"
        del: "delOption"
        get: "getOption"
        search: "searchOption"
        set: "setOption"
      always_send: ["type"]
      apply: "dnsmasq/service/reconfigure"
  block:
    - name: Hand out the LAN DNS server
      routerops.opnsense.item:
        items:
          - fields:
              type: "set"
              option: "6"
              interface: "lan"
              value: "10.250.1.1"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a DHCP option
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
| `always_send` | fields the module sends with every update, even if they did not change |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

OPNsense clears the fields that do not fit `type` on a write that sends it, as the GUI always does, so the module sends `type` on every update. `type: set` clears `set_tag`, and `type: match` clears `tag`, `interface` and `force`. Send only the fields that fit, or every run shows a change. `option` takes the DHCP option number (`6` is dns-server). Options made in the GUI often have no description, and two of those collide, so give each one a description before managing it here.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `dhcp_options` in [`Dnsmasq.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/Dnsmasq.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `type` | yes | `set` | `set`, `match` | OptionField |
| `option` | |  | `optgroup1`, `optgroup2`, `optgroup3` | JsonKeyValueStoreField |
| `option6` | |  | `optgroup1`, `optgroup2`, `optgroup3` | JsonKeyValueStoreField |
| `interface` | |  |  | InterfaceField |
| `tag` | |  |  | ModelRelationField, multiple |
| `set_tag` | |  |  | ModelRelationField |
| `value` | |  |  | StrictTextField |
| `force` | |  |  | BooleanField |
| `description` | yes |  |  | DescriptionField |

## Dnsmasq DHCP range

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: Dnsmasq DNS/DHCP: Settings" (`page-services-dnsforwarder`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Dnsmasq DHCP range
  module_defaults:
    routerops.opnsense.item:
      path: "dnsmasq/settings"
      key: "range"
      lookup: ["interface", "start_addr"]
      actions:
        add: "addRange"
        del: "delRange"
        get: "getRange"
        search: "searchRange"
        set: "setRange"
      apply: "dnsmasq/service/reconfigure"
  block:
    - name: Add a DHCP range on LAN
      routerops.opnsense.item:
        items:
          - fields:
              interface: "lan"
              start_addr: "10.250.1.200"
              end_addr: "10.250.1.219"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a DHCP range
  routerops.opnsense.item:
    items:
      - fields:
          interface: "lan"
          start_addr: "10.250.1.200"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `interface`, `start_addr`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

A range serves DHCP once Dnsmasq is enabled, which it is by default, and listens on the range's interface, by default only `lan`. With `dhcp.default_fw_rules` on, the firewall opens DHCP on the listen interfaces, or on every range interface when Dnsmasq listens on all. The lookup leaves out `constructor`, so two IPv6 ranges built from interfaces with the same `interface` and `start_addr` collide. Give them distinct start addresses. Every apply also reloads the firewall rules.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `dhcp_ranges` in [`Dnsmasq.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/Dnsmasq.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `interface` | yes |  |  | InterfaceField |
| `set_tag` | |  |  | ModelRelationField |
| `start_addr` | yes |  |  | RangeAddressField |
| `end_addr` | |  |  | RangeAddressField |
| `subnet_mask` | |  |  | NetworkField |
| `constructor` | |  |  | InterfaceField |
| `mode` | |  | `static` | OptionField, multiple |
| `prefix_len` | |  |  | IntegerField |
| `lease_time` | |  |  | IntegerField |
| `domain_type` | | `range` | `interface`, `range` | OptionField |
| `domain` | |  |  | HostnameField |
| `nosync` | |  |  | BooleanField |
| `ra_mode` | |  | `ra-only`, `slaac`, `ra-names`, `ra-stateless`, `ra-advrouter`, `off-link` | OptionField, multiple |
| `ra_priority` | |  | `high`, `low` | OptionField |
| `ra_mtu` | |  |  | IntegerField |
| `ra_interval` | |  |  | IntegerField |
| `ra_router_lifetime` | |  |  | IntegerField |
| `description` | |  |  | DescriptionField |
