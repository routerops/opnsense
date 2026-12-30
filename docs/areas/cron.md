<!-- Generated from meta/areas.yml by make docs; do not edit. -->
# Area `cron`

## Cron job

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `cron/settings` |
| Key | `job` |
| Actions | `add: addJob`, `del: delJob`, `get: getJob`, `search: searchJobs`, `set: setJob` |
| Lookup | `description` |
| Item ids | `uuid` |
| Apply | `cron/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-system-cron` ("System: Settings: Cron", `api/cron/*`) |
| Minimum OPNsense | - |
| Plugin | - |
| Stage | v0 |

`command` is a configd action. `cron/settings/getJob` lists the ones allowed. If a firmware update removes a job's `command`, every later write to that job fails with a validation error on `job.command`. Jobs other parts of OPNsense register (an `origin` other than `cron`) keep their `command` and `parameters` and cannot be deleted. Never use `purge`. The module finds a job by its description, so keep descriptions unique. The apply answers `ok` even when cron fails to restart.

### Fields

Read from `jobs.job` in [`Cron.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Cron/Cron.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `origin` | TextField | yes | `cron` |  |
| `enabled` | BooleanField | yes | `1` |  |
| `minutes` | TextField | yes | `0` |  |
| `hours` | TextField | yes | `0` |  |
| `days` | TextField | yes | `*` |  |
| `months` | TextField | yes | `*` |  |
| `weekdays` | TextField | yes | `*` |  |
| `who` | TextField | yes | `root` |  |
| `command` | ConfigdActionsField | yes |  |  |
| `parameters` | TextField |  |  |  |
| `description` | DescriptionField | yes |  |  |

### Examples

```yaml
- name: Run a job every night
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "cron/settings"
    key: "job"
    lookup: ["description"]
    actions:
      add: "addJob"
      del: "delJob"
      get: "getJob"
      search: "searchJobs"
      set: "setJob"
    apply: "cron/service/reconfigure"
    items:
      - fields:
          description: "routerops example"
          command: "firmware changelog cron"
          minutes: "30"
          hours: "3"

- name: Remove a job
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "cron/settings"
    key: "job"
    lookup: ["description"]
    actions:
      add: "addJob"
      del: "delJob"
      get: "getJob"
      search: "searchJobs"
      set: "setJob"
    apply: "cron/service/reconfigure"
    items:
      - fields:
          description: "routerops example"
        state: "absent"
```
