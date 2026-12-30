<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `syslog`

## Syslog destination

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Settings: Logging" (`page-diagnostics-logs-settings-targets`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Syslog destination
  module_defaults:
    routerops.opnsense.item:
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
  block:
    - name: Send firewall logs to a collector
      routerops.opnsense.item:
        items:
          - fields:
              description: "routerops example"
              transport: "udp4"
              hostname: "10.250.1.42"
              port: "514"
              facility: ["local0"]
              level: ["info", "notice", "warn", "err", "crit", "alert", "emerg"]
```

More tasks for the same `block`:

```yaml
- name: Remove a destination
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

Always send `transport`, because the model default `udp` is not a valid option. TLS transports need `certificate`, the refid of a Trust certificate. An IP address in `hostname` must match the transport's address family.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `destinations.destination` in [`Syslog.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Syslog/Syslog.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `enabled` | | `1` |  | BooleanField |
| `transport` | yes |  | `udp4`, `tcp4`, `udp6`, `tcp6`, `tls4`, `tls6` | OptionField |
| `program` | |  |  | JsonKeyValueStoreField, multiple |
| `level` | |  | `debug`, `info`, `notice`, `warn`, `err`, `crit`, `alert`, `emerg` | OptionField, multiple |
| `facility` | |  | `kern`, `user`, `mail`, `daemon`, `auth`, `syslog`, `lpr`, `news`, `uucp`, `cron`, `authpriv`, `ftp`, `ntp`, `security`, `console`, `local0`, `local1`, `local2`, `local3`, `local4`, `local5`, `local6`, `local7` | OptionField, multiple |
| `hostname` | yes |  |  | HostnameField |
| `certificate` | |  |  | CertificateField |
| `port` | | `514` |  | PortField |
| `rfc5424` | | `0` |  | BooleanField |
| `suppress` | | `0` |  | BooleanField |
| `description` | yes |  |  | DescriptionField |
