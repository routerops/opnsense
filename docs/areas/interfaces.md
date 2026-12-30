<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `interfaces`

## Assignment

Module: `routerops.opnsense.item`. The API user needs the privilege "Interfaces: Assign network ports" (`page-interfaces-assignnetworkports`). Needs OPNsense 26.7.6 or newer. [Usage](../usage.md) shows how to connect.

```yaml
- name: Assignment
  module_defaults:
    routerops.opnsense.item:
      path: "interfaces/assignment"
      key: "interface"
      lookup: ["descr"]
      id_format: "name"
      apply: "interfaces/assignment/reconfigure"
  block:
    - name: Assign a VLAN with a static address
      routerops.opnsense.item:
        items:
          - fields:
              if: "vlan0.4009"
              descr: "rt_example"
              enable: true
              lock: false
              type4: "staticv4"
              ipaddr: "10.250.49.1/24"
              type6: ""
```

More tasks for the same `block`:

```yaml
- name: Remove an assignment
  routerops.opnsense.item:
    items:
      - fields:
          descr: "rt_example"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `id_format` | items in this area have a name as their ID instead of a UUID |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Items are keyed by the interface name (`opt1`). The outcome `uuid` is that name, which a virtual IP takes as `interface`. The apply runs `interface apply` for every pending interface change, including ones made in the GUI, and can cut the management connection when it touches the interface you connect through. Set `lock: false`, or OPNsense refuses the delete. Deleting an assignment also deletes its firewall and NAT rules but leaves its virtual IPs behind, so delete those first. `type6: ""` means no IPv6. The examples assign the VLAN from the VLAN example, which must exist first.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `interface` in [`NetworkInterface.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/NetworkInterface.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `descr` | yes |  |  | IfDescField |
| `identifier` | |  |  | TextField |
| `pending_action` | |  |  | TextField |
| `icon` | |  |  | TextField, not stored |
| `optgroup` | |  |  | TextField, not stored |
| `if` | yes |  |  | DeviceField |
| `lock` | | `1` |  | BooleanField |
| `enable` | | `1` |  | BooleanField |
| `blockpriv` | |  |  | BooleanField |
| `blockbogons` | |  |  | BooleanField |
| `spoofmac` | |  |  | MacAddressField |
| `promisc` | |  |  | BooleanField |
| `media` | |  |  | MediaTypesField |
| `hw_settings_overwrite` | |  |  | BooleanField |
| `disablechecksumoffloading` | |  |  | BooleanField |
| `disablesegmentationoffloading` | |  |  | BooleanField |
| `disablelargereceiveoffloading` | |  |  | BooleanField |
| `disablevlanhwfilter` | | `0` | `0`, `1`, `2` | OptionField |
| `gateway_interface` | |  |  | BooleanField |
| `mtu` | |  |  | IntegerField |
| `mss` | |  |  | IntegerField |
| `type4` | |  | `staticv4`, `dhcp`, `pppoe`, `ppp`, `pptp`, `l2tp` | OptionField |
| `type6` | |  | `staticv6`, `dhcp6`, `linklocal`, `slaac`, `6rd`, `6to4`, `idassoc6`, `track6`, `pppoev6` | OptionField |
| `ipaddr` | |  |  | NetworkField |
| `ipaddrv6` | |  |  | NetworkField |
| `alias-address` | |  |  | NetworkField |
| `alias-subnet` | |  |  | IntegerField |
| `dhcprejectfrom` | |  |  | NetworkField |
| `dhcphostname` | |  |  | HostnameField |
| `dhcphonourmtu` | |  |  | BooleanField |
| `dhcpvlanprio` | |  | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `dhcp_send_options` | |  |  | Dhcp4SendOptionsField |
| `dhcp_request_options` | |  |  | Dhcp4RequestOptionsField |
| `dhcp6vlanprio` | |  | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `dhcp6-ia-pd-len` | | `0` | `0`, `1`, `2`, `3`, `4`, `5`, `6`, `7`, `8`, `9`, `10`, `11`, `12`, `13`, `14`, `15`, `16`, `none` | OptionField |
| `dhcp6prefixonly` | |  |  | BooleanField |
| `dhcp6_request_dns` | |  |  | BooleanField |
| `dhcp6-information-only` | |  |  | BooleanField |
| `dhcp6-ia-pd-send-hint` | |  |  | BooleanField |
| `dhcp6_rapid_commit` | |  |  | BooleanField |
| `dhcp6-prefix-id` | |  |  | TextField |
| `dhcp6_ifid` | |  |  | TextField |
| `dhcp6_assoc_pd` | |  |  | IntegerField |
| `dhcp6_send_options` | |  |  | Dhcp6SendOptionsField |
| `dhcp6_request_options` | |  |  | Dhcp6RequestOptionsField |
| `prefix-6rd` | |  |  | NetworkField |
| `gateway-6rd` | |  |  | NetworkField |
| `prefix-6rd-v4plen` | |  |  | IntegerField |
| `prefix-6rd-v4addr` | |  |  | NetworkField |
| `track6-interface` | |  |  | InterfaceField |
| `track6-prefix-id` | |  |  | TextField |
| `track6_ifid` | |  |  | TextField |
| `track6_prefix_range` | |  |  | IntegerField |
| `track6_assoc_pd` | |  |  | IntegerField |
| `dhcpd6track6allowoverride` | |  |  | BooleanField |
| `gateway` | |  |  | GatewayField |
| `gatewayv6` | |  |  | GatewayField |

## Virtual IP

Module: `routerops.opnsense.item`. The API user needs the privilege "Interfaces: Virtual IPs: Settings" (`page-firewall-virtualipaddress-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Virtual IP
  module_defaults:
    routerops.opnsense.item:
      path: "interfaces/vip_settings"
      key: "vip"
      lookup: ["descr"]
      secret_fields: ["password"]
      apply: "interfaces/vip_settings/reconfigure"
  block:
    - name: Add an IP alias on LAN
      routerops.opnsense.item:
        items:
          - fields:
              mode: "ipalias"
              interface: "lan"
              network: "10.250.1.250/24"
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a virtual IP
  routerops.opnsense.item:
    items:
      - fields:
          descr: "routerops example"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Send the address as `network`. OPNsense reads and returns it in that form, not as `subnet` and `subnet_bits`. The API returns a CARP `password` in clear, so name it in `secret_fields`.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `vip` in [`Vip.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/Vip.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `interface` | yes |  |  | VipInterfaceField |
| `mode` | | `ipalias` | `ipalias`, `carp`, `proxyarp` | OptionField |
| `subnet` | |  |  | VipNetworkField |
| `subnet_bits` | |  |  | VipNetworkField |
| `gateway` | |  |  | NetworkField |
| `noexpand` | | `0` |  | BooleanField |
| `nobind` | | `0` |  | BooleanField |
| `password` (secret) | |  |  | TextField |
| `vhid` | |  |  | IntegerField |
| `advbase` | | `1` |  | IntegerField |
| `advskew` | | `0` |  | IntegerField |
| `peer` | |  |  | NetworkField |
| `peer6` | |  |  | NetworkField |
| `nosync` | | `0` |  | BooleanField |
| `address` | |  |  | TextField, not stored |
| `vhid_txt` | |  |  | TextField, not stored |
| `descr` | yes |  |  | DescriptionField |
| `network` | | | | API only: address and prefix length (`10.250.1.240/24`), which OPNsense stores as `subnet` and `subnet_bits` |

## VLAN

Module: `routerops.opnsense.item`. The API user needs the privilege "Interfaces: VLAN" (`page-interfaces-vlan-edit`). [Usage](../usage.md) shows how to connect.

```yaml
- name: VLAN
  module_defaults:
    routerops.opnsense.item:
      path: "interfaces/vlan_settings"
      key: "vlan"
      lookup: ["descr"]
      apply: "interfaces/vlan_settings/reconfigure"
  block:
    - name: Add a VLAN on the LAN port
      routerops.opnsense.item:
        items:
          - fields:
              if: "vtnet1"
              tag: 4009
              vlanif: "vlan0.4009"
              descr: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a VLAN
  routerops.opnsense.item:
    items:
      - fields:
          descr: "routerops example"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Set `vlanif` (`vlan0.<tag>`) so you know the device name before you assign the VLAN. OPNsense refuses to delete a VLAN that is assigned as an interface.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `vlan` in [`Vlan.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/Vlan.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `if` | yes |  |  | VlanInterfaceField |
| `tag` | yes |  |  | IntegerField |
| `pcp` | | `0` | `1`, `0`, `2`, `3`, `4`, `5`, `6`, `7` | OptionField |
| `proto` | |  | `802.1q`, `802.1ad` | OptionField |
| `descr` | yes |  |  | DescriptionField |
| `vlanif` | yes |  |  | TextField |
