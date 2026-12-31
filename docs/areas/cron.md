<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `cron`

## Cron job

Module: `routerops.opnsense.item`, preset: `cron_job`. The API user needs the privilege "System: Settings: Cron" (`page-system-cron`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Run a job every night
  routerops.opnsense.item:
    preset: cron_job
    items:
      - fields:
          description: "routerops example"
          command: "firmware changelog cron"
          minutes: "30"
          hours: "3"

- name: Remove a job
  routerops.opnsense.item:
    preset: cron_job
    items:
      - fields:
          description: "routerops example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `description`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

`command` is a configd action. `cron/settings/getJob` lists the ones allowed. If a firmware update removes a job's `command`, every later write to that job fails with a validation error on `job.command`. Jobs other parts of OPNsense register (an `origin` other than `cron`) keep their `command` and `parameters` and cannot be deleted. Never use `purge`. The apply answers `ok` even when cron fails to restart.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `jobs.job` in [`Cron.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Cron/Cron.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `origin` | | `cron` |  | TextField |
| `enabled` | | `1` |  | BooleanField |
| `minutes` | | `0` |  | TextField |
| `hours` | | `0` |  | TextField |
| `days` | | `*` |  | TextField |
| `months` | | `*` |  | TextField |
| `weekdays` | | `*` |  | TextField |
| `who` | | `root` |  | TextField |
| `command` | yes |  |  | ConfigdActionsField |
| `parameters` | |  |  | TextField |
| `description` | yes |  |  | DescriptionField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `cron/settings` | the API controller |
| `key` | `job` | the name under which its answers hold the data |
| `lookup` | `description` | how the module finds an existing item |
| `actions` | search: `searchJobs`, get: `getJob`, add: `addJob`, set: `setJob`, del: `delJob` | the API action names |
| `apply` | `cron/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
