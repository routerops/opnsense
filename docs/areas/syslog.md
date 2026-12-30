<!-- Generated from meta/areas.yml by make docs; do not edit. -->
# Area `syslog`

## Syslog destination

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `syslog/settings` |
| Key | `destination` |
| Actions | `add: addDestination`, `del: delDestination`, `get: getDestination`, `search: searchDestinations`, `set: setDestination` |
| Lookup | `description` |
| Item ids | `uuid` |
| Apply | `syslog/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-diagnostics-logs-settings-targets` ("System: Settings: Logging", `api/syslog/*`) |
| Minimum OPNsense | - |
| Plugin | - |
| Stage | v0 |

Always send `transport`, because the model default `udp` is not a valid option. TLS transports need `certificate`, the refid of a Trust certificate. An IP address in `hostname` must match the transport's address family. The module finds a destination by its description, so keep descriptions unique.

### Fields

Read from `destinations.destination` in [`Syslog.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Syslog/Syslog.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `enabled` | BooleanField | yes | `1` |  |
| `transport` | OptionField | yes | `udp` | `udp4`, `tcp4`, `udp6`, `tcp6`, `tls4`, `tls6` |
| `program` | JsonKeyValueStoreField, multiple |  |  |  |
| `level` | OptionField, multiple |  |  | `debug`, `info`, `notice`, `warn`, `err`, `crit`, `alert`, `emerg` |
| `facility` | OptionField, multiple |  |  | `kern`, `user`, `mail`, `daemon`, `auth`, `syslog`, `lpr`, `news`, `uucp`, `cron`, `authpriv`, `ftp`, `ntp`, `security`, `console`, `local0`, `local1`, `local2`, `local3`, `local4`, `local5`, `local6`, `local7` |
| `hostname` | HostnameField | yes |  |  |
| `certificate` | CertificateField |  |  |  |
| `port` | PortField | yes | `514` |  |
| `rfc5424` | BooleanField | yes | `0` |  |
| `suppress` | BooleanField | yes | `0` |  |
| `description` | DescriptionField |  |  |  |

### Examples

```yaml
- name: Send firewall logs to a collector
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "syslog/settings"
    key: "destination"
    lookup: ["description"]
    actions:
      add: "addDestination"
      del: "delDestination"
      get: "getDestination"
      search: "searchDestinations"
      set: "setDestination"
    apply: "syslog/service/reconfigure"
    items:
      - fields:
          description: "routerops example"
          transport: "udp4"
          hostname: "10.250.1.42"
          port: "514"
          facility: ["local0"]
          level: ["info", "notice", "warn", "err", "crit", "alert", "emerg"]

- name: Remove a destination
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "syslog/settings"
    key: "destination"
    lookup: ["description"]
    actions:
      add: "addDestination"
      del: "delDestination"
      get: "getDestination"
      search: "searchDestinations"
      set: "setDestination"
    apply: "syslog/service/reconfigure"
    items:
      - fields:
          description: "routerops example"
        state: "absent"
```
