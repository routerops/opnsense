<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `openvpn`

## OpenVPN client-specific override

Module: `routerops.opnsense.item`. The API user needs the privilege "VPN: OpenVPN: Client Specific Override" (`page-openvpn-csc`). [Usage](../usage.md) shows how to connect.

```yaml
- name: OpenVPN client-specific override
  module_defaults:
    routerops.opnsense.item:
      path: "openvpn/client_overwrites"
      key: "cso"
      lookup: ["common_name"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
  block:
    - name: Give a client a fixed tunnel address
      routerops.opnsense.item:
        items:
          - fields:
              common_name: "rt-example-client"
              tunnel_network: "10.250.82.10/24"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove an override
  routerops.opnsense.item:
    items:
      - fields:
          common_name: "rt-example-client"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `common_name`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |

### Good to know

OpenVPN reads the overrides when a client connects, so there is nothing to apply. An empty `servers` applies the override to every server. Otherwise list instance uuids.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `Overwrites.Overwrite` in [`OpenVPN.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/OpenVPN/OpenVPN.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `servers` | |  |  | OpenVPNServerField, multiple |
| `common_name` | yes |  |  | StrictTextField |
| `block` | | `0` |  | BooleanField |
| `push_reset` | | `0` |  | BooleanField |
| `tunnel_network` | |  |  | NetworkField |
| `tunnel_networkv6` | |  |  | NetworkField |
| `local_networks` | |  |  | NetworkField |
| `remote_networks` | |  |  | NetworkField |
| `route_gateway` | |  |  | NetworkField |
| `redirect_gateway` | |  | `local`, `autolocal`, `def1`, `bypass-dhcp`, `bypass-dns`, `block-local`, `ipv6`, `!ipv4` | OptionField, multiple |
| `register_dns` | | `0` |  | BooleanField |
| `dns_domain` | |  |  | HostnameField |
| `dns_domain_search` | |  |  | HostnameField |
| `dns_servers` | |  |  | NetworkField |
| `ntp_servers` | |  |  | NetworkField |
| `wins_servers` | |  |  | NetworkField |
| `description` | |  |  | DescriptionField |

## OpenVPN instance

Module: `routerops.opnsense.item`. The API user needs the privileges "VPN: OpenVPN: Instances" (`page-openvpn-instances`) and "Status: OpenVPN" (`page-status-openvpn`). [Usage](../usage.md) shows how to connect.

```yaml
- name: OpenVPN instance
  module_defaults:
    routerops.opnsense.item:
      path: "openvpn/instances"
      key: "instance"
      lookup: ["description"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
      secret_fields: ["password", "auth-gen-token-secret"]
      apply: "openvpn/service/reconfigure"
  block:
    - name: Run an OpenVPN server
      routerops.opnsense.item:
        items:
          - fields:
              role: "server"
              dev_type: "tun"
              proto: "udp"
              port: "11942"
              server: "10.250.82.0/24"
              cert: "CERT_REFID"
              description: "routerops example"
            write_only:
              vpnid: ""
```

More tasks for the same `block`:

```yaml
- name: Remove an OpenVPN instance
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
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

`vpnid` goes under `write_only`, not under `fields`, because OPNsense never returns it. [Usage](../usage.md#set-and-rotate-a-password) shows how to change it later.

### Good to know

`cert` and `ca` take a `refid` from the Trust areas. `tls_key` takes the uuid of a static key. OPNsense numbers instances itself, but only when `vpnid` arrives empty, so send `vpnid: ""` in `write_only`. The apply needs the privilege "Status: OpenVPN" and starts, restarts or stops every changed instance. In the examples, replace `CERT_REFID` with the `refid` the example in the Certificate section returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `Instances.Instance` in [`OpenVPN.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/OpenVPN/OpenVPN.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `vpnid` (write-only) | yes |  |  | VPNIdField |
| `enabled` | | `1` |  | BooleanField |
| `dev_type` | | `tun` | `tun`, `tap`, `ovpn` | OptionField |
| `verb` | | `3` | `0`, `1`, `2`, `3`, `4`, `5`, `6`, `7`, `8`, `9`, `10`, `11` | OptionField |
| `proto` | | `udp` | `udp`, `udp4`, `udp6`, `tcp`, `tcp4`, `tcp6` | OptionField |
| `port` | |  |  | PortField |
| `port-share` | |  |  | IPPortField |
| `local` | |  |  | NetworkField |
| `topology` | | `subnet` | `net30`, `p2p`, `subnet` | OptionField |
| `remote` | |  |  | RemoteHostField |
| `role` | | `server` | `client`, `server` | OptionField |
| `server` | |  |  | NetworkField |
| `server_ipv6` | |  |  | NetworkField |
| `nopool` | |  |  | BooleanField |
| `bridge_gateway` | |  |  | NetworkField |
| `bridge_pool` | |  |  | TextField |
| `route` | |  |  | NetworkField |
| `push_route` | |  |  | NetworkField |
| `push_excluded_routes` | |  |  | NetworkField |
| `cert` | |  |  | CertificateField |
| `crl` | |  |  | CertificateField |
| `ca` | |  |  | CertificateField |
| `cert_depth` | |  | `1`, `2`, `3`, `4`, `5` | OptionField |
| `remote_cert_tls` | | `0` |  | BooleanField |
| `verify_client_cert` | | `require` | `none`, `require` | OptionField |
| `use_ocsp` | | `0` |  | BooleanField |
| `auth` | |  | `BLAKE2b512`, `BLAKE2s256`, `MD4`, `MD5`, `MD5-SHA1`, `RIPEMD160`, `SHA1`, `SHA224`, `SHA256`, `SHA3-224`, `SHA3-256`, `SHA3-384`, `SHA3-512`, `SHA384`, `SHA512`, `SHA512-224`, `SHA512-256`, `SHAKE128`, `SHAKE256`, `whirlpool`, `none` | OptionField |
| `data-ciphers` | |  | `AES-128-GCM`, `AES-192-GCM`, `AES-256-GCM`, `CHACHA20-POLY1305`, `AES-128-CBC`, `AES-192-CBC`, `AES-256-CBC`, `AES-128-CFB`, `AES-192-CFB`, `AES-256-CFB`, `AES-128-CFB1`, `AES-192-CFB1`, `AES-256-CFB1`, `AES-128-CFB8`, `AES-192-CFB8`, `AES-256-CFB8`, `AES-128-OFB`, `AES-192-OFB`, `AES-256-OFB` | OptionField, multiple |
| `data-ciphers-fallback` | |  | `AES-128-GCM`, `AES-192-GCM`, `AES-256-GCM`, `CHACHA20-POLY1305`, `AES-128-CBC`, `AES-192-CBC`, `AES-256-CBC`, `AES-128-CFB`, `AES-192-CFB`, `AES-256-CFB`, `AES-128-CFB1`, `AES-192-CFB1`, `AES-256-CFB1`, `AES-128-CFB8`, `AES-192-CFB8`, `AES-256-CFB8`, `AES-128-OFB`, `AES-192-OFB`, `AES-256-OFB` | OptionField |
| `tls_key` | |  |  | ModelRelationField |
| `authmode` | |  |  | AuthenticationServerField, multiple |
| `local_group` | |  |  | AuthGroupField |
| `various_flags` | |  | `block-ipv6`, `client-to-client`, `duplicate-cn`, `float`, `passtos`, `persist-remote-ip`, `remote-random`, `route-noexec`, `route-nopull`, `explicit-exit-notify`, `fast-io` | OptionField, multiple |
| `various_push_flags` | |  | `block-ipv6`, `block-outside-dns`, `register-dns`, `explicit-exit-notify` | OptionField, multiple |
| `push_inactive` | |  |  | IntegerField |
| `username_as_common_name` | | `0` |  | BooleanField |
| `strictusercn` | | `0` | `0`, `1`, `2` | OptionField |
| `username` | |  |  | TextField |
| `password` (secret) | |  |  | TextField |
| `maxclients` | |  |  | IntegerField |
| `keepalive_interval` | |  |  | IntegerField |
| `keepalive_timeout` | |  |  | IntegerField |
| `reneg-sec` | |  |  | IntegerField |
| `auth-gen-token` | |  |  | IntegerField |
| `auth-gen-token-renewal` | |  |  | IntegerField |
| `auth-gen-token-secret` (secret) | |  |  | TextField |
| `provision_exclusive` | | `0` |  | BooleanField |
| `redirect_gateway` | |  | `local`, `autolocal`, `def1`, `bypass-dhcp`, `bypass-dns`, `block-local`, `ipv6`, `!ipv4` | OptionField, multiple |
| `route_metric` | |  |  | IntegerField |
| `register_dns` | | `0` |  | BooleanField |
| `dns_domain` | |  |  | HostnameField |
| `dns_domain_search` | |  |  | HostnameField |
| `dns_servers` | |  |  | NetworkField |
| `ntp_servers` | |  |  | NetworkField |
| `tun_mtu` | |  |  | IntegerField |
| `fragment` | |  |  | IntegerField |
| `mssfix` | |  |  | BooleanField |
| `carp_depend_on` | |  |  | VirtualIPField |
| `description` | yes |  |  | DescriptionField |
| `compress_migrate` | |  |  | BooleanField |
| `ifconfig-pool-persist` | |  |  | BooleanField |
| `http-proxy` | |  |  | IPPortField |
| `verify-x509-name` | |  |  | StrictTextField |

## OpenVPN static key

Module: `routerops.opnsense.item`. The API user needs the privileges "VPN: OpenVPN: Instances" (`page-openvpn-instances`) and "Status: OpenVPN" (`page-status-openvpn`). [Usage](../usage.md) shows how to connect.

```yaml
- name: OpenVPN static key
  module_defaults:
    routerops.opnsense.item:
      path: "openvpn/instances"
      key: "statickey"
      lookup: ["description"]
      actions:
        add: "addStaticKey"
        del: "delStaticKey"
        get: "getStaticKey"
        search: "searchStaticKey"
        set: "setStaticKey"
      secret_fields: ["key"]
      apply: "openvpn/service/reconfigure"
  block:
    - name: Add a TLS crypt key
      routerops.opnsense.item:
        items:
          - fields:
              mode: "crypt"
              key: "EXAMPLE_STATIC_KEY"
              description: "routerops example"
```

More tasks for the same `block`:

```yaml
- name: Remove a static key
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
| `secret_fields` | fields the module hides in its output |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

Generate `key` with `openvpn/instances/gen_key/tls-crypt`, or `tls-auth` and `tls-crypt-v2-server` to match `mode`. OPNsense deletes a key even while an instance uses it as `tls_key`. The API returns the key. The diff and the return values mask it. In the examples, replace `EXAMPLE_STATIC_KEY` with a generated key.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `StaticKeys.StaticKey` in [`OpenVPN.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/OpenVPN/OpenVPN.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `mode` | | `crypt` | `auth`, `crypt`, `crypt-v2` | OptionField |
| `key` (secret) | yes |  |  | TextField |
| `description` | yes |  |  | DescriptionField |
