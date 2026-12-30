<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `kea`

## Kea DHCPv4 general

Module: `routerops.opnsense.settings`. The API user needs the privilege "Services: DHCP: Kea(v4)" (`page-dhcp-kea-v4`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Kea DHCPv4 general
  module_defaults:
    routerops.opnsense.settings:
      path: "kea/dhcpv4"
      key: "dhcpv4.general"
      apply: "kea/service/reconfigure"
  block:
    - name: Set the default lease time
      routerops.opnsense.settings:
        fields:
          valid_lifetime: 7200
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Kea serves DHCP only with `enabled: true` and at least one entry in `interfaces`. Saving rewrites the router, DNS and NTP options of every subnet that collects them automatically and lies on an interface.

### Fields

Fields you leave out keep their value. The list comes from `general` in [`KeaDhcpv4.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/KeaDhcpv4.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enabled` | `0` |  | BooleanField |
| `manual_config` |  |  | BooleanField |
| `interfaces` |  |  | InterfaceField, multiple |
| `service_sockets_max_retries` |  |  | IntegerField |
| `service_sockets_retry_wait_time` |  |  | IntegerField |
| `valid_lifetime` | `4000` |  | IntegerField |
| `decline_probation_period` |  |  | IntegerField |
| `fwrules` | `1` |  | BooleanField |
| `dhcp_socket_type` | `raw` | `udp`, `raw` | OptionField |
| `compatibility` |  | `exclude-first-last-24`, `ignore-dhcp-server-identifier`, `ignore-rai-link-selection`, `lenient-option-parsing` | OptionField, multiple |

## DHCPv4 reservation

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: DHCP: Kea(v4)" (`page-dhcp-kea-v4`). [Usage](../usage.md) shows how to connect.

```yaml
- name: DHCPv4 reservation
  module_defaults:
    routerops.opnsense.item:
      path: "kea/dhcpv4"
      key: "reservation"
      lookup: ["subnet", "hw_address", "client_id"]
      actions:
        add: "addReservation"
        del: "delReservation"
        get: "getReservation"
        search: "searchReservation"
        set: "setReservation"
      apply: "kea/service/reconfigure"
  block:
    - name: Reserve an address
      routerops.opnsense.item:
        items:
          - fields:
              subnet: "SUBNET_UUID"
              hw_address: "02:00:00:00:69:01"
              client_id: ""
              ip_address: "10.250.69.10"
              hostname: "rt-example"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a reservation
  routerops.opnsense.item:
    items:
      - fields:
          subnet: "SUBNET_UUID"
          hw_address: "02:00:00:00:69:01"
          client_id: ""
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `subnet`, `hw_address`, `client_id`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`subnet` is the uuid of a subnet. Register it from the subnet's outcome. Reservations hold MAC addresses and host names, which can be personal data, and `--diff` prints them. OPNsense stores `hw_address` as sent but checks it for duplicates regardless of case, so send it in the same case on every run. A run in another case fails with "Duplicate entry exists." A reservation sets either `hw_address` or `client_id`. Send the other one as `""`, because the lookup needs both. In the examples, replace `SUBNET_UUID` with the `uuid` the subnet example returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `reservations.reservation` in [`KeaDhcpv4.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/KeaDhcpv4.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `subnet` | yes |  |  | ModelRelationField |
| `ip_address` | |  |  | NetworkField |
| `hw_address` | yes |  |  | MacAddressField |
| `client_id` | yes |  |  | TextField |
| `hostname` | |  |  | HostnameField |
| `description` | |  |  | DescriptionField |
| `next_server` | |  |  | NetworkField |
| `server_hostname` | |  |  | StrictTextField |
| `boot_file_name` | |  |  | StrictTextField |
| `option_data.domain_name_servers` | |  |  | NetworkField |
| `option_data.domain_search` | |  |  | HostnameField |
| `option_data.routers` | |  |  | NetworkField |
| `option_data.static_routes` | |  |  | KeaStaticRoutesField |
| `option_data.classless_static_route` | |  |  | KeaClasslessStaticRouteField |
| `option_data.domain_name` | |  |  | HostnameField |
| `option_data.ntp_servers` | |  |  | NetworkField |
| `option_data.time_servers` | |  |  | NetworkField |
| `option_data.tftp_server_name` | |  |  | TextField |
| `option_data.boot_file_name` | |  |  | TextField |
| `option` | |  |  | ModelRelationField, multiple |

## DHCPv4 subnet

Module: `routerops.opnsense.item`. The API user needs the privilege "Services: DHCP: Kea(v4)" (`page-dhcp-kea-v4`). [Usage](../usage.md) shows how to connect.

```yaml
- name: DHCPv4 subnet
  module_defaults:
    routerops.opnsense.item:
      path: "kea/dhcpv4"
      key: "subnet4"
      lookup: ["subnet"]
      actions:
        add: "addSubnet"
        del: "delSubnet"
        get: "getSubnet"
        search: "searchSubnet"
        set: "setSubnet"
      separators:
        pools: "\n"
      secret_fields: ["ddns_domain_key_secret"]
      apply: "kea/service/reconfigure"
  block:
    - name: Add a subnet
      routerops.opnsense.item:
        items:
          - fields:
              subnet: "10.250.69.0/24"
              pools: ["10.250.69.100-10.250.69.199"]
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a subnet
  routerops.opnsense.item:
    items:
      - fields:
          subnet: "10.250.69.0/24"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `subnet`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `separators` | the character between list values, where it is not a comma |
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

While `option_data_autocollect` is on, leave the `option_data` fields unset, because OPNsense fills them on every general save. Since 26.7.11 new subnets have `option_data_autocollect` off. Set it to `true` if OPNsense should collect the options. You cannot delete a subnet that a reservation uses, so delete its reservations first. Each `pools` entry is one `start-end` range or one CIDR.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `subnets.subnet4` in [`KeaDhcpv4.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/KeaDhcpv4.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `interface` | |  |  | InterfaceField |
| `match_code` | |  | `optgroup1`, `optgroup2` | JsonKeyValueStoreField |
| `match_encoding` | |  | `hex`, `ipv4-address`, `ipv6-address`, `uint8`, `uint16`, `uint32`, `int32`, `boolean`, `string`, `fqdn` | OptionField |
| `match_data` | |  |  | KeaOptionDataField |
| `subnet_id` | | next free number |  | AutoNumberField |
| `subnet` | yes |  |  | NetworkField |
| `valid_lifetime` | |  |  | IntegerField |
| `next_server` | |  |  | NetworkField |
| `server_hostname` | |  |  | StrictTextField |
| `boot_file_name` | |  |  | StrictTextField |
| `option_data_autocollect` | | `0` |  | BooleanField |
| `option_data.domain_name_servers` | |  |  | NetworkField |
| `option_data.domain_search` | |  |  | HostnameField |
| `option_data.routers` | |  |  | NetworkField |
| `option_data.static_routes` | |  |  | KeaStaticRoutesField |
| `option_data.classless_static_route` | |  |  | KeaClasslessStaticRouteField |
| `option_data.domain_name` | |  |  | HostnameField |
| `option_data.ntp_servers` | |  |  | NetworkField |
| `option_data.time_servers` | |  |  | NetworkField |
| `option_data.tftp_server_name` | |  |  | TextField |
| `option_data.boot_file_name` | |  |  | TextField |
| `option_data.v6_only_preferred` | |  |  | IntegerField |
| `option_data.v4_dnr` | |  |  | TextField |
| `option` | |  |  | ModelRelationField, multiple |
| `match-client-id` | | `1` |  | BooleanField |
| `allocator` | |  | `iterative`, `random`, `flq` | OptionField |
| `pools` | |  |  | KeaPoolsField |
| `ping_check` | | `0` |  | BooleanField |
| `ddns_forward_zone` | |  |  | HostnameField |
| `ddns_reverse_zone` | |  |  | HostnameField |
| `ddns_qualifying_suffix` | |  |  | HostnameField |
| `ddns_dns_server` | |  |  | NetworkField |
| `ddns_dns_port` | |  |  | PortField |
| `ddns_domain_key_name` | |  |  | TextField |
| `ddns_domain_key_secret` (secret) | |  |  | Base64Field |
| `ddns_domain_key_algorithm` | |  | `hmac-md5`, `hmac-sha1`, `hmac-sha224`, `hmac-sha256`, `hmac-sha384`, `hmac-sha512` | OptionField |
| `ddns_override_no_update` | |  |  | BooleanField |
| `ddns_override_client_update` | |  |  | BooleanField |
| `ddns_update_on_renew` | |  |  | BooleanField |
| `ddns_conflict_resolution_mode` | |  | `no-check-with-dhcid`, `check-exists-with-dhcid`, `no-check-without-dhcid` | OptionField |
| `description` | |  |  | DescriptionField |
