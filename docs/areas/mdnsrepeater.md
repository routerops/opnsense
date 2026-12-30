<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `mdnsrepeater`

## mDNS repeater

Module: `routerops.opnsense.settings`. The API user needs the privilege "Services: mDNS Repeater" (`page-services-mdnsrepeater`). Install the plugin `os-mdns-repeater`. [Usage](../usage.md) shows how to connect.

```yaml
- name: mDNS repeater
  module_defaults:
    routerops.opnsense.settings:
      path: "mdnsrepeater/settings"
      key: "mdnsrepeater"
      apply: "mdnsrepeater/service/reconfigure"
  block:
    - name: Repeat mDNS between two networks
      routerops.opnsense.settings:
        fields:
          enabled: true
          interfaces: ["lan", "wan"]
          blocklist: ["10.250.120.0/24"]
```

Copy the options under `module_defaults` as they are. Put your own values under `fields`, and list only the fields you want to manage.

| Option | What it does here |
|---|---|
| `path`, `key` | the API controller, and the name under which its answers hold the data |
| `apply` | the API call that applies the change. The module calls it once, and only after it changed something |

### Good to know

The repeater needs at least two interfaces. With only one, the apply answers that the service failed to start. Every apply restarts the repeater.

### Fields

Fields you leave out keep their value. The list comes from [`MDNSRepeater.xml`](https://github.com/opnsense/plugins/blob/26.7.11/net/mdns-repeater/src/opnsense/mvc/app/models/OPNsense/MDNSRepeater/MDNSRepeater.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enabled` | `0` |  | BooleanField |
| `enablecarp` | `0` |  | BooleanField |
| `interfaces` | `lan` |  | InterfaceField, multiple |
| `blocklist` |  |  | NetworkField |
