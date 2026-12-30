<!-- Generated from meta/areas.yml by make docs; do not edit. -->
# Area `mdnsrepeater`

## mDNS repeater

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.settings` |
| Path | `mdnsrepeater/settings` |
| Key | `mdnsrepeater` |
| Actions | default |
| Lookup | - |
| Apply | `mdnsrepeater/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-services-mdnsrepeater` ("Services: mDNS Repeater", `api/mdnsrepeater/*`) |
| Minimum OPNsense | - |
| Plugin | `os-mdns-repeater` |
| Stage | v0 |

The repeater needs at least two interfaces. With only one, the apply answers that the service failed to start. Every apply restarts the repeater.

### Fields

Read from [`MDNSRepeater.xml`](https://github.com/opnsense/plugins/blob/26.7.11/net/mdns-repeater/src/opnsense/mvc/app/models/OPNsense/MDNSRepeater/MDNSRepeater.xml) of `opnsense/plugins`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `enabled` | BooleanField | yes | `0` |  |
| `enablecarp` | BooleanField | yes | `0` |  |
| `interfaces` | InterfaceField, multiple | yes | `lan` |  |
| `blocklist` | NetworkField |  |  |  |

### Example

```yaml
- name: Repeat mDNS between two networks
  routerops.opnsense.settings:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "mdnsrepeater/settings"
    key: "mdnsrepeater"
    apply: "mdnsrepeater/service/reconfigure"
    fields:
      enabled: true
      interfaces: ["lan", "wan"]
      blocklist: ["10.250.120.0/24"]
```
