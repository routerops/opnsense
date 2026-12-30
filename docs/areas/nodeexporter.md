<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `nodeexporter`

## node_exporter general

Module: `routerops.opnsense.settings`. The API user needs the privilege "Services: Prometheus Exporter" (`page-services-nodeexporter`). Install the plugin `os-node_exporter`. [Usage](../usage.md) shows how to connect.

```yaml
- name: node_exporter general
  module_defaults:
    routerops.opnsense.settings:
      path: "nodeexporter/general"
      key: "general"
      apply: "nodeexporter/service/reconfigure"
  block:
    - name: Enable node_exporter on port 9100
      routerops.opnsense.settings:
        fields:
          enabled: true
          listenport: 9100
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Fields

Fields you leave out keep their value. The list comes from [`General.xml`](https://github.com/opnsense/plugins/blob/26.7.11/sysutils/node_exporter/src/opnsense/mvc/app/models/OPNsense/NodeExporter/General.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enabled` | `0` |  | BooleanField |
| `listenaddress` | `0.0.0.0` |  | NetworkField |
| `listenport` | `9100` |  | PortField |
| `cpu` |  |  | BooleanField |
| `exec` |  |  | BooleanField |
| `filesystem` |  |  | BooleanField |
| `loadavg` |  |  | BooleanField |
| `meminfo` |  |  | BooleanField |
| `netdev` |  |  | BooleanField |
| `time` |  |  | BooleanField |
| `devstat` |  |  | BooleanField |
| `interrupts` |  |  | BooleanField |
| `ntp` |  |  | BooleanField |
| `zfs` |  |  | BooleanField |
