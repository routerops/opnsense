<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `nodeexporter`

## node_exporter general

Module: `routerops.opnsense.settings`, preset: `nodeexporter_general`. The API user needs the privilege "Services: Prometheus Exporter" (`page-services-nodeexporter`). Install the plugin `os-node_exporter`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Enable node_exporter on port 9100
  routerops.opnsense.settings:
    preset: nodeexporter_general
    fields:
      enabled: true
      listenport: 9100
```

Put your own values under `fields`, and list only the fields you want to manage.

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

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `nodeexporter/general` | the API controller |
| `key` | `general` | the name under which its answers hold the data |
| `apply` | `nodeexporter/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
