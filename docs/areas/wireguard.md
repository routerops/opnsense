<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `wireguard`

## WireGuard peer

Module: `routerops.opnsense.item`, preset: `wireguard_peer`. The API user needs the privilege "VPN: WireGuard: Configuration" (`page-wireguard-config`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a WireGuard peer
  routerops.opnsense.item:
    preset: wireguard_peer
    items:
      - fields:
          name: "rt-example-peer"
          pubkey: "EXAMPLE_PEER_PUBKEY"
          tunneladdress: ["10.250.92.2/32"]
          servers: ["SERVER_UUID"]

- name: Remove a WireGuard peer
  routerops.opnsense.item:
    preset: wireguard_peer
    items:
      - fields:
          name: "rt-example-peer"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

`servers` lists the uuids of the servers the peer belongs to. OPNsense reads it on every write and drops the peer from every server when it is missing, so the module always sends it. List it in every present item. `tunneladdress` keeps the order you send. `keepalive` takes 1 to 65535. Leave it out for none. The API returns the pre-shared key and the peer private key OPNsense keeps for its configuration generator. The diff and the return values mask both. In the examples, replace `EXAMPLE_PEER_PUBKEY` with the peer's public key and `SERVER_UUID` with the `uuid` the example in the WireGuard server section returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `clients.client` in [`Client.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Wireguard/Client.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `pubkey` | yes |  |  | Base64Field |
| `psk` (secret) | |  |  | Base64Field |
| `tunneladdress` | yes |  |  | NetworkField |
| `serveraddress` | |  |  | HostnameField |
| `serverport` | |  |  | PortField |
| `endpoint` | |  |  | IPPortField, not stored |
| `keepalive` | |  |  | IntegerField |
| `servers` | yes |  |  | ModelRelationField, multiple, not stored |
| `privkey` (secret) | |  |  | Base64Field |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `wireguard/client` | the API controller |
| `key` | `client` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `searchClient`, get: `getClient`, add: `addClient`, set: `setClient`, del: `delClient` | the API action names |
| `ordered_fields` | `tunneladdress` | lists where the order matters |
| `secret_fields` | `psk`, `privkey` | fields the module hides in its output |
| `always_send` | `servers` | fields the module sends with every update, even if they did not change |
| `apply` | `wireguard/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## WireGuard server

Module: `routerops.opnsense.item`, preset: `wireguard_server`. The API user needs the privilege "VPN: WireGuard: Configuration" (`page-wireguard-config`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a WireGuard server
  routerops.opnsense.item:
    preset: wireguard_server
    items:
      - fields:
          name: "rt-example"
          privkey: "EXAMPLE_SERVER_PRIVKEY"
          pubkey: "EXAMPLE_SERVER_PUBKEY"
          port: "51822"
          tunneladdress: ["10.250.92.1/24"]

- name: Remove a WireGuard server
  routerops.opnsense.item:
    preset: wireguard_server
    items:
      - fields:
          name: "rt-example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Create the key pair with `wireguard/server/key_pair` and send `privkey` and `pubkey`. OPNsense does not derive the public key. Attach peers through the peer's `servers`, never through `peers`. OPNsense numbers servers itself (`instance`, interface `wgN`). WireGuard runs only after `wireguard/general` `enabled` is set. The apply answers `ok` even when the configuration fails. The API returns the private key. The diff and the return values mask it. In the examples, replace `EXAMPLE_SERVER_PRIVKEY` and `EXAMPLE_SERVER_PUBKEY` with a generated key pair.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `servers.server` in [`Server.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Wireguard/Server.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `instance` | | next free number |  | AutoNumberField |
| `pubkey` | |  |  | Base64Field |
| `privkey` (secret) | yes |  |  | Base64Field |
| `port` | |  |  | PortField |
| `mtu` | |  |  | IntegerField |
| `dns` | |  |  | NetworkField |
| `tunneladdress` | |  |  | NetworkField |
| `disableroutes` | | `0` |  | BooleanField |
| `gateway` | |  |  | NetworkField |
| `carp_depend_on` | |  |  | VirtualIPField |
| `peers` | |  |  | ModelRelationField, multiple |
| `debug` | | `0` |  | BooleanField |
| `cnfFilename` | |  |  | TextField, not stored |
| `statFilename` | |  |  | TextField, not stored |
| `interface` | |  |  | TextField, not stored |
| `endpoint` | |  |  | TextField |
| `peer_dns` | |  |  | TextField |
| `allowed_ips` | |  |  | TextField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `wireguard/server` | the API controller |
| `key` | `server` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `searchServer`, get: `getServer`, add: `addServer`, set: `setServer`, del: `delServer` | the API action names |
| `secret_fields` | `privkey` | fields the module hides in its output |
| `apply` | `wireguard/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
