<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `cron`

## Cron job

Module: `routerops.opnsense.item`. The API user needs the privilege "System: Settings: Cron" (`page-system-cron`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Cron job
  module_defaults:
    routerops.opnsense.item:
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
  block:
    - name: Run a job every night
      routerops.opnsense.item:
        items:
          - fields:
              description: "routerops example"
              command: "firmware changelog cron"
              minutes: "30"
              hours: "3"
```

More tasks for the same `block`:

```yaml
- name: Remove a job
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
