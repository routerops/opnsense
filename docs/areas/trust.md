<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `trust`

## Certificate authority

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Trust: Authorities" (`page-system-camanager`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Certificate authority
  module_defaults:
    routerops.opnsense.item:
      path: "trust/ca"
      key: "ca"
      lookup: ["descr"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
      secret_fields: ["prv", "prv_payload"]
  block:
    - name: Create an internal CA
      routerops.opnsense.item:
        return_fields: ["refid"]
        items:
          - fields:
              descr: "routerops example ca"
            write_only:
              action: "internal"
              commonname: "routerops-example-ca"
              country: "AT"
```

More tasks for the same `block`:

```yaml
- name: Remove a CA
  routerops.opnsense.item:
    items:
      - fields:
          descr: "routerops example ca"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `secret_fields` | fields the module hides in its output |

`action`, `key_type`, `digest`, `lifetime`, `commonname`, `country`, `city`, `state`, `organization`, `organizationalunit`, `email` go under `write_only`, not under `fields`, because OPNsense never returns them. [Usage](../usage.md#set-and-rotate-a-password) shows how to change them later.

### Good to know

The fields that create the CA (`action`, `commonname`, the key and lifetime settings) are not stored, so they go in `write_only` and are sent only when the CA is added. OPNsense applies a CA as soon as it is saved, so there is nothing to apply. Read the `refid` that certificates and OpenVPN instances refer to with `return_fields: [refid]`. You cannot delete a CA that a certificate or an OpenVPN instance uses. OPNsense answers HTTP 500 "CA in use". The API returns the private key. The diff and the return values mask it. Put an imported key (`prv_payload`) in `write_only`.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `ca` in [`Ca.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Trust/Ca.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `refid` | |  |  | TextField |
| `descr` | yes |  |  | DescriptionField |
| `crt` | |  |  | TextField |
| `prv` (secret) | |  |  | TextField |
| `serial` | |  |  | IntegerField |
| `caref` | |  |  | CertificateField |
| `action` (write-only) | | `internal` | `existing`, `internal`, `ocsp` | OptionField, not stored |
| `key_type` (write-only) | | `2048` | `512`, `1024`, `2048`, `3072`, `4096`, `7680`, `8192`, `prime256v1`, `secp384r1`, `secp521r1` | OptionField, not stored |
| `digest` (write-only) | | `sha256` | `sha1`, `sha224`, `sha256`, `sha384`, `sha512` | OptionField, not stored |
| `lifetime` (write-only) | | `825` |  | IntegerField, not stored |
| `city` (write-only) | |  |  | TextField, not stored |
| `state` (write-only) | |  |  | TextField, not stored |
| `organization` (write-only) | |  |  | TextField, not stored |
| `organizationalunit` (write-only) | |  |  | TextField, not stored |
| `country` (write-only) | | `NL` |  | CountryField, not stored |
| `email` (write-only) | |  |  | TextField, not stored |
| `commonname` (write-only) | |  |  | TextField, not stored |
| `ocsp_uri` | |  |  | UrlField, not stored |
| `crt_payload` | |  |  | TextField, not stored |
| `prv_payload` (secret) | |  |  | TextField, not stored |
| `refcount` | |  |  | IntegerField, not stored |
| `name` | |  |  | TextField, not stored |
| `valid_from` | |  |  | TextField, not stored |
| `valid_to` | |  |  | TextField, not stored |

## Certificate

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Trust: Certificates" (`page-system-certmanager`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Certificate
  module_defaults:
    routerops.opnsense.item:
      path: "trust/cert"
      key: "cert"
      lookup: ["descr"]
      actions:
        add: "add"
        del: "del"
        get: "get"
        search: "search"
        set: "set"
      secret_fields: ["prv", "prv_payload"]
  block:
    - name: Create a server certificate
      routerops.opnsense.item:
        return_fields: ["refid"]
        items:
          - fields:
              descr: "routerops example server"
              caref: "CA_REFID"
            write_only:
              action: "internal"
              cert_type: "server_cert"
              commonname: "rt-example-server"
```

More tasks for the same `block`:

```yaml
- name: Remove a certificate
  routerops.opnsense.item:
    items:
      - fields:
          descr: "routerops example server"
        state: "absent"
```

Copy the options under `module_defaults` as they are. Put your own values under `items`. One task can hold several items.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `lookup` | how the module finds an existing item: by `descr`. The value must be unique. If you change it, the module adds a second item and does not rename the first |
| `actions` | the API action names of this area. They differ from the module defaults, so copy all of them |
| `secret_fields` | fields the module hides in its output |

`action`, `key_type`, `digest`, `lifetime`, `cert_type`, `private_key_location`, `commonname`, `country`, `city`, `state`, `organization`, `organizationalunit`, `email`, `altnames_dns`, `altnames_ip`, `altnames_uri`, `altnames_email` go under `write_only`, not under `fields`, because OPNsense never returns them. [Usage](../usage.md#set-and-rotate-a-password) shows how to change them later.

### Good to know

`caref` is the `refid` of the signing CA. The fields that create the certificate (`action`, `cert_type`, `commonname`, the key, lifetime and alternative names) are not stored, so they go in `write_only` and are sent only when the certificate is added. Separate several `altnames_dns` with a newline. Every update reissues the certificate with the same key. You cannot delete a certificate that an OpenVPN instance uses. OPNsense answers HTTP 500 "Item in use by". The API returns the private key. The diff and the return values mask it. Put an imported key (`prv_payload`) in `write_only`. Do not use `private_key_location: local`. OPNsense then returns the new key only once, in the answer to the add, and the module does not return it, so the key is lost. In the examples, replace `CA_REFID` with the `refid` the example in the Certificate authority section returns.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `cert` in [`Cert.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Trust/Cert.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `refid` | |  |  | TextField |
| `descr` | yes |  |  | DescriptionField |
| `caref` | |  |  | CertificateField |
| `crt` | |  |  | TextField |
| `csr` | |  |  | TextField |
| `prv` (secret) | |  |  | TextField |
| `action` (write-only) | | `internal` | `internal`, `external`, `import`, `sign_csr`, `import_csr`, `reissue`, `manual` | OptionField, not stored |
| `key_type` (write-only) | | `2048` | `512`, `1024`, `2048`, `3072`, `4096`, `7680`, `8192`, `prime256v1`, `secp384r1`, `secp521r1` | OptionField, not stored |
| `digest` (write-only) | | `sha256` | `sha1`, `sha224`, `sha256`, `sha384`, `sha512` | OptionField, not stored |
| `cert_type` (write-only) | | `usr_cert` | `usr_cert`, `server_cert`, `combined_server_client`, `v3_ca` | OptionField, not stored |
| `lifetime` (write-only) | | `397` |  | IntegerField, not stored |
| `private_key_location` (write-only) | | `firewall` | `firewall`, `local` | OptionField, not stored |
| `city` (write-only) | |  |  | TextField, not stored |
| `state` (write-only) | |  |  | TextField, not stored |
| `organization` (write-only) | |  |  | TextField, not stored |
| `organizationalunit` (write-only) | |  |  | TextField, not stored |
| `country` (write-only) | | `NL` |  | CountryField, not stored |
| `email` (write-only) | |  |  | TextField, not stored |
| `commonname` (write-only) | |  |  | TextField, not stored |
| `ocsp_uri` | |  |  | UrlField, not stored |
| `altnames_dns` (write-only) | |  |  | TextField, not stored |
| `altnames_ip` (write-only) | |  |  | TextField, not stored |
| `altnames_uri` (write-only) | |  |  | TextField, not stored |
| `altnames_email` (write-only) | |  |  | TextField, not stored |
| `crt_payload` | |  |  | TextField, not stored |
| `csr_payload` | |  |  | TextField, not stored |
| `prv_payload` (secret) | |  |  | TextField, not stored |
| `rfc3280_purpose` | |  |  | TextField, not stored |
| `in_use` | |  |  | BooleanField, not stored |
| `is_user` | |  |  | BooleanField, not stored |
| `name` | |  |  | TextField, not stored |
| `valid_from` | |  |  | TextField, not stored |
| `valid_to` | |  |  | TextField, not stored |
