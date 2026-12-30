<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `ipsec`

## IPsec child

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Connections" (`page-vpn-ipsec-connections`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec child
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/connections"
      key: "child"
      lookup: ["connection", "description"]
      actions:
        add: "addChild"
        del: "delChild"
        get: "getChild"
        search: "searchChild"
        set: "setChild"
      apply: "ipsec/service/reconfigure"
  block:
    - name: Add a tunnel child
      routerops.opnsense.item:
        items:
          - fields:
              connection: "EXAMPLE_CONNECTION_UUID"
              mode: "tunnel"
              local_ts: ["10.250.111.0/24"]
              remote_ts: ["10.250.116.0/24"]
              description: "routerops example child"
```

More tasks for the same `block`:

```yaml
- name: Remove a child
  routerops.opnsense.item:
    items:
      - fields:
          connection: "EXAMPLE_CONNECTION_UUID"
          description: "routerops example child"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `connection`, `description`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`connection` is the uuid of an IPsec connection. Deleting the connection deletes its children too. A VTI pairs with a child through the same `reqid`. OPNsense does not check it. The apply needs IPsec enabled, as described for the IPsec connection. In the examples, replace `EXAMPLE_CONNECTION_UUID` with the `uuid` the connection example returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `children.child` in [`Swanctl.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/Swanctl.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `connection` | yes |  |  | ModelRelationField |
| `reqid` | |  |  | IntegerField |
| `esp_proposals` | | `default` |  | IPsecProposalField, multiple |
| `sha256_96` | | `0` |  | BooleanField |
| `start_action` | | `start` | `none`, `trap\|start`, `route`, `start`, `trap` | OptionField |
| `close_action` | | `none` | `none`, `trap`, `start` | OptionField |
| `dpd_action` | | `clear` | `clear`, `trap`, `start` | OptionField |
| `mode` | | `tunnel` | `tunnel`, `transport`, `pass`, `drop` | OptionField |
| `policies` | | `1` |  | BooleanField |
| `local_ts` | |  |  | NetworkField |
| `remote_ts` | |  |  | NetworkField |
| `rekey_time` | | `3600` |  | IntegerField |
| `replay_window` | |  |  | IntegerField |
| `description` | yes |  |  | DescriptionField |

## IPsec connection

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Connections" (`page-vpn-ipsec-connections`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec connection
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/connections"
      key: "connection"
      lookup: ["description"]
      actions:
        add: "addConnection"
        del: "delConnection"
        get: "getConnection"
        search: "searchConnection"
        set: "setConnection"
      apply: "ipsec/service/reconfigure"
  block:
    - name: Add a site-to-site connection
      routerops.opnsense.item:
        items:
          - fields:
              description: "routerops example"
              version: "2"
              local_addrs: ["10.250.1.1"]
              remote_addrs: ["10.250.110.4"]
```

More tasks for the same `block`:

```yaml
- name: Remove a connection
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

Deleting a connection also deletes its local and remote authentications and children. Do not send `local_ts` and `remote_ts`. OPNsense fills them from the children. Enable IPsec first with `ipsec/connections/toggle/1`, as shown in [Usage](../usage.md#call-an-action-the-modules-do-not-cover). While IPsec is disabled and stopped, every apply fails with `Service "ipsec" failed to stop.` Every apply reloads the firewall rules.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `Connections.Connection` in [`Swanctl.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/Swanctl.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `proposals` | | `default` |  | IPsecProposalField, multiple |
| `unique` | | `no` | `no`, `never`, `keep`, `replace` | OptionField |
| `aggressive` | | `0` |  | BooleanField |
| `version` | | `2` | `0`, `1`, `2` | OptionField |
| `mobike` | | `1` |  | BooleanField |
| `local_addrs` | |  |  | IKEAddressField |
| `local_port` | |  | ``, `4500` | OptionField |
| `remote_addrs` | |  |  | IKEAddressField |
| `remote_port` | |  | ``, `4500` | OptionField |
| `encap` | | `0` |  | BooleanField |
| `reauth_time` | |  |  | IntegerField |
| `rekey_time` | |  |  | IntegerField |
| `over_time` | |  |  | IntegerField |
| `dpd_delay` | |  |  | IntegerField |
| `dpd_timeout` | |  |  | IntegerField |
| `pools` | |  |  | PoolsField, multiple |
| `send_certreq` | | `1` |  | BooleanField |
| `send_cert` | |  | `ifasked`, `never`, `always` | OptionField |
| `keyingtries` | |  |  | IntegerField |
| `description` | yes |  |  | DescriptionField |
| `local_ts` | |  |  | TextField, not stored |
| `remote_ts` | |  |  | TextField, not stored |

## IPsec local authentication

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Connections" (`page-vpn-ipsec-connections`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec local authentication
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/connections"
      key: "local"
      lookup: ["connection", "description"]
      actions:
        add: "addLocal"
        del: "delLocal"
        get: "getLocal"
        search: "searchLocal"
        set: "setLocal"
      apply: "ipsec/service/reconfigure"
  block:
    - name: Authenticate the local side with a pre-shared key
      routerops.opnsense.item:
        items:
          - fields:
              connection: "EXAMPLE_CONNECTION_UUID"
              auth: "psk"
              id: "rt-example-local.routerops.test"
              description: "routerops example local"
```

More tasks for the same `block`:

```yaml
- name: Remove the local authentication
  routerops.opnsense.item:
    items:
      - fields:
          connection: "EXAMPLE_CONNECTION_UUID"
          description: "routerops example local"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `connection`, `description`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`connection` is the uuid of an IPsec connection. Deleting the connection deletes this entry too. The apply needs IPsec enabled, as described for the IPsec connection. In the examples, replace `EXAMPLE_CONNECTION_UUID` with the `uuid` the connection example returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `locals.local` in [`Swanctl.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/Swanctl.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `connection` | yes |  |  | ModelRelationField |
| `round` | | `0` |  | IntegerField |
| `auth` | | `psk` | `psk`, `pubkey`, `eap-tls`, `eap-mschapv2`, `xauth-pam`, `eap-radius` | OptionField |
| `id` | |  |  | StrictTextField |
| `eap_id` | |  |  | StrictTextField |
| `certs` | |  |  | CertificateField, multiple |
| `pubkeys` | |  |  | ModelRelationField, multiple |
| `description` | yes |  |  | DescriptionField |

## IPsec pre-shared key

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Edit Pre-Shared Keys" (`page-vpn-ipsec-editkeys`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec pre-shared key
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/pre_shared_keys"
      key: "preSharedKey"
      lookup: ["ident", "remote_ident"]
      secret_fields: ["Key"]
      apply: "ipsec/service/reconfigure"
  block:
    - name: Add a pre-shared key
      routerops.opnsense.item:
        items:
          - fields:
              ident: "rt-example-local.routerops.test"
              remote_ident: "rt-example-remote.routerops.test"
              keyType: "PSK"
              Key: "EXAMPLE_PSK"
```

More tasks for the same `block`:

```yaml
- name: Remove a pre-shared key
  routerops.opnsense.item:
    items:
      - fields:
          ident: "rt-example-local.routerops.test"
          remote_ident: "rt-example-remote.routerops.test"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `ident`, `remote_ident`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`ident` and `remote_ident` together identify a key. The API returns the key. The diff and the return values mask it. The apply needs IPsec enabled, as described for the IPsec connection.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `preSharedKeys.preSharedKey` in [`IPsec.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/IPsec.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `ident` | yes |  |  | TextField |
| `remote_ident` | yes |  |  | TextField |
| `keyType` | | `PSK` | `PSK`, `EAP` | OptionField |
| `Key` (secret) | |  |  | TextField |
| `description` | |  |  | DescriptionField |

## IPsec remote authentication

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Connections" (`page-vpn-ipsec-connections`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec remote authentication
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/connections"
      key: "remote"
      lookup: ["connection", "description"]
      actions:
        add: "addRemote"
        del: "delRemote"
        get: "getRemote"
        search: "searchRemote"
        set: "setRemote"
      apply: "ipsec/service/reconfigure"
  block:
    - name: Authenticate the remote side with a pre-shared key
      routerops.opnsense.item:
        items:
          - fields:
              connection: "EXAMPLE_CONNECTION_UUID"
              auth: "psk"
              id: "rt-example-remote.routerops.test"
              description: "routerops example remote"
```

More tasks for the same `block`:

```yaml
- name: Remove the remote authentication
  routerops.opnsense.item:
    items:
      - fields:
          connection: "EXAMPLE_CONNECTION_UUID"
          description: "routerops example remote"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `connection`, `description`. The combination must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`connection` is the uuid of an IPsec connection. Deleting the connection deletes this entry too. The apply needs IPsec enabled, as described for the IPsec connection. In the examples, replace `EXAMPLE_CONNECTION_UUID` with the `uuid` the connection example returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `remotes.remote` in [`Swanctl.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/Swanctl.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `connection` | yes |  |  | ModelRelationField |
| `round` | | `0` |  | IntegerField |
| `auth` | | `psk` | `psk`, `pubkey`, `eap-tls`, `eap-mschapv2`, `xauth-pam`, `eap-radius` | OptionField |
| `id` | |  |  | StrictTextField |
| `eap_id` | |  |  | StrictTextField |
| `groups` | |  |  | AuthGroupField, multiple |
| `certs` | |  |  | CertificateField, multiple |
| `cacerts` | |  |  | CertificateField, multiple |
| `pubkeys` | |  |  | ModelRelationField, multiple |
| `description` | yes |  |  | DescriptionField |

## IPsec VTI

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: IPsec: Connections" (`page-vpn-ipsec-connections`). [Usage](../usage.md) shows how to connect.

```yaml
- name: IPsec VTI
  module_defaults:
    routerops.opnsense.item:
      path: "ipsec/vti"
      key: "vti"
      lookup: ["reqid"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
      apply: "ipsec/service/reconfigure"
  block:
    - name: Add a route-based tunnel interface
      routerops.opnsense.item:
        items:
          - fields:
              reqid: "103"
              local: "10.250.117.1"
              remote: "10.250.117.2"
              tunnel_local: "10.250.115.5"
              tunnel_remote: "10.250.115.6"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a VTI
  routerops.opnsense.item:
    items:
      - fields:
          reqid: "103"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `reqid`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

`reqid` identifies a VTI and pairs it with the child of the same `reqid`. Send `local` and `remote` together or leave both out. Legacy tunnels show up in the search with ids like `ipsec1000`. The module leaves them alone. The apply needs IPsec enabled, as described for the IPsec connection.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `VTIs.VTI` in [`Swanctl.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/Swanctl.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `reqid` | yes |  |  | IntegerField |
| `local` | |  |  | NetworkField |
| `remote` | |  |  | NetworkField |
| `tunnel_local` | yes |  |  | NetworkField |
| `tunnel_remote` | yes |  |  | NetworkField |
| `tunnel_local2` | |  |  | NetworkField |
| `tunnel_remote2` | |  |  | NetworkField |
| `skip_fw` | |  |  | BooleanField |
| `origin` | |  |  | TextField, not stored |
| `description` | |  |  | DescriptionField |
