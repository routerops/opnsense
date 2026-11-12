# Plan 4e.1: Auth user, cron job, syslog destination Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Catalog entry, field file, integration test and generated section for the Auth user, the cron job and the syslog destination.

**Architecture:** No module change. Three `item` entries in the plan 4c.1 pattern; the user password goes through `write_only`, the rest are plain fields.

**Tech Stack:** as plan 4b.

**Spec:** `docs/superpowers/specs/2026-10-17-routerops-opnsense-design.md`, "Scope" (v0: Auth user, Cron job, Syslog destination) and "Module behaviour" (`write_only` for a user password, an `UpdateOnlyTextField`). Tracking: row 4e. Depends on plan 4d.3 and the 26.7.9 bump (PR #10). Followed by plan 4e.2 (`2026-11-13-plan-4e2-plugins.md`). Facts: research of 13.11.2026 against `opnsense/core` tag 26.7.9.

## Global Constraints

- Everything from plan 4d.1's Global Constraints holds, except its test data; every new entry has `tested: ["26.7.9"]`.
- Branch `plan-4e-system-plugins` from `main`; plans 4e.1, 4e.2 and 4e.3 share it and one pull request.
- Test data is invented: users `rt-test-one`, `rt-test-two`, example `rt-example`, passwords from `ansible.builtin.password` lookups registered with `no_log: true`, example `EXAMPLE_PASSWORD`; cron jobs and syslog destinations `routerops test one` / `two`, examples `routerops example`; syslog hosts `10.250.1.40`, `10.250.1.41`, example `10.250.1.42`.
- Catalog ids and test files: `auth_user`, `cron_job`, `syslog_destination`; tests `test-auth-user-item.yml`, `test-cron-job-item.yml`, `test-syslog-destination-item.yml`; changelog fragment `changelogs/fragments/areas-system.yml`.
- Never purge in a test: the user list holds `root` and the integration API user, the cron list holds jobs other components registered.

### API facts (26.7.9)

| Item | path | key | actions | apply | model, node | privilege |
|---|---|---|---|---|---|---|
| User | `auth/user` | `user` | `search` `get` `add` `set` `del` | none (add, set and del run `auth sync user <name>` inline) | `Auth/User.xml`, `user` | `page-system-usermanager` "System: Access: Management", `api/auth/user/*` (`Core/ACL/ACL.xml:556-567`) |
| Cron job | `cron/settings` | `job` | `searchJobs` `getJob` `addJob` `setJob` `delJob` | `cron/service/reconfigure` | `Cron/Cron.xml`, `jobs.job` | `page-system-cron` "System: Settings: Cron", `api/cron/*` |
| Syslog destination | `syslog/settings` | `destination` | `searchDestinations` `getDestination` `addDestination` `setDestination` `delDestination` | `syslog/service/reconfigure` | `Syslog/Syslog.xml`, `destinations.destination` | `page-diagnostics-logs-settings-targets` "System: Settings: Logging", `api/syslog/*` |

| Fact | Consequence |
|---|---|
| User: `name` required and unique; `password` is an `UpdateOnlyTextField` (get returns `""`, an empty value is ignored); a password is required unless `scrambled_password` is set (`User.xml:9-34`, `User.php:155-157`) | lookup `[name]`, `write_only: [password]`; the note says a rotated password needs `update_write_only: always` |
| User: `group_memberships` (GIDs) is volatile, written into the group model by `setBaseHook`, read back from the groups' `member` lists (`UserController.php:58-111`, `GroupMembershipField.php:40-63`) | Task 1 records the shape `get` returns; Task 2 reruns a user with a membership for `changed=0` |
| User: `otp_seed` comes back in plain text from `get`; `apikeys` always reads `""`; `uid` is assigned from 2000 up (`User.xml:28`, `ApiKeyField.php:41-44`, `UidField.php:53-97`) | never send `uid` or `apikeys`; the OTP seed is a fact for `docs/limits.md` |
| User: deleting a system user (`root`) or the logged-in user is refused; a system user's name and `scope` cannot change; a change that would lock the caller out of `api/auth/user` is refused (`User.php:144-154`, `UserController.php:58-111,244-253`) | the note warns against `purge` |
| Cron: `description` and `command` required; `command` is a configd action that has a description; `origin` default `cron`; no unique constraint; `setJob` is not an upsert (unknown uuid -> `failed`) (`Cron.xml:8-65`, `SettingsController.php:61-98`) | lookup `[description]`; Task 1 picks a harmless `command` from the `getJob` option list |
| Cron: a job with `origin` other than `cron` refuses changes to `command` and `parameters` and refuses deletion while its configd action exists (`SettingsController.php:69-81,128-139`); such jobs sit in the same list | the note warns against `purge` and says registered jobs can only be toggled or rescheduled |
| Cron apply answers `status: ok` whatever `cron restart` returns (`Cron/Api/ServiceController.php:47-58`) | fact for `docs/limits.md` |
| Syslog: `transport` required, options `udp4` `tcp4` `udp6` `tcp6` `tls4` `tls6`, model default `udp` is not one of them; `hostname` and `port` (default 514) required; `suppress` new and required in 26.7.9 (default 0); TLS needs `certificate`; an IP host must match the transport's address family (`Syslog.xml:23-102`, `Syslog.php:54-77`) | every example sends `transport`; lookup `[description]`; the test asserts the missing-transport failure |
| Syslog apply: template reload, then `syslog reload`; answers `status` `ok` or `failed` (`ApiMutableServiceControllerBase.php:186-233`) | standard apply |
| No entry sets `$internalModelUseSafeDelete`; deleting is never refused for being in use | nothing to test |

## Review Focus

- A user rerun with the same password: expect `changed=0`, since `write_only` is never compared (Task 2 asserts it).
- A user run with `update_write_only: always`: expect `changed=1` on every run and the password masked in the diff (Task 2 asserts both).
- A syslog destination without `transport`: expect a `validations` failure naming `destination.transport`, not a silent `udp` (Task 4 asserts it).
- A user with `group_memberships`: expect a rerun `changed=0` despite the field being volatile (Task 2 asserts it).
- A cron job whose `command` is no longer offered after a firmware update: expect a `validations` failure naming `job.command`; no test (the VM offers the command), the note says so.

---

### Task 1: Live facts

**Files:** none committed; a throwaway `tests/integration/facts-system.yml`, deleted after the step.

- [ ] **Step 1:** After `make integration-reset`: GET `auth/user/search` and record whether `root` and the API user appear and which columns the rows hold; add user `rt-facts` with a password and `group_memberships` set to the `admins` GID (read it from `auth/group/search`), GET it and record the shape of `group_memberships`, `password` and `otp_seed`; GET `cron/settings/getJob` without uuid and record three `command` option keys with descriptions, pick one that only reads (for example a status or changelog fetch) for the tests; GET `cron/settings/searchJobs` and record any rows with `origin` other than `cron`; add a syslog destination without `transport` and record the `validations` key; add one with `transport: udp4`, `hostname: 10.250.1.40`, POST `syslog/service/reconfigure` and record the answer. Reset the VM; delete the playbook.
- [ ] **Step 2:** If `group_memberships` does not come back in a shape the normalisation turns into the sent list, stop and report to the owner.

### Task 2: Auth user

**Files:**
- Modify: `meta/areas.yml`, generated files (`make docs`), `docs/testing.md`
- Create: `meta/fields/auth_user.yml`, `tests/integration/test-auth-user-item.yml`, `changelogs/fragments/areas-system.yml`

- [ ] **Step 1: Catalog entry** `auth_user`: `area: auth`, `title: Auth user`, `module: item`, values from the tables, `lookup: [name]`, `write_only: [password]`, `stage: v0`, `tested: ["26.7.9"]`; note: "`password` is never returned, so it is set when the user is created; rotate it with `update_write_only: always`. Never send `uid` or `apikeys`. `group_memberships` takes group GIDs. Never use `purge`: the list holds `root` and the API user, and OPNsense refuses to delete them. The OTP seed is readable through the API." Examples: "Add a user" (`name: rt-example`, `descr: routerops example`, `write_only: {password: EXAMPLE_PASSWORD}`), "Remove a user" (`name`, `state: absent`).
- [ ] **Step 2: Run** `make fields ID=auth_user`, `make docs`.
- [ ] **Step 3: Write the test** in the plan 4c.1 Task 3 pattern: users `rt-test-one`, `rt-test-two` with passwords from lookups; rerun `changed=0`; update `descr`; a run with `update_write_only: always` and a new password -> `changed`, the diff text holds neither password; `rt-test-two` with `group_memberships` set to the `admins` GID, rerun `changed=0`; invalid `name: "RT Test"` -> `validations` naming `user.name`; examples twice with `EXAMPLE_PASSWORD` replaced by a lookup (plan 4d.1 placeholder pattern); cleanup with query.
- [ ] **Step 4: Run** `make integration-reset`, `make integration-local TARGET=test-auth-user-item`. Expected: `failed=0`.
- [ ] **Step 5: Fault check:** a copy with a changed idempotency value must FAIL; a copy that moves `password` from `write_only` into `fields` must FAIL the rerun `changed=0` assert. Reset the VM.
- [ ] **Step 6:** Fragment `areas-system.yml` (`minor_changes`): "Catalog entries, field tables and integration tests for the Auth user, the cron job and the syslog destination." `make check`, verified-runs row, commit -> "Add the Auth user area".

### Task 3: Cron job

**Files:** as Task 2 for `cron_job`, test `test-cron-job-item.yml`.

- [ ] **Step 1: Catalog entry:** `area: cron`, `title: Cron job`, `key: job`, `actions` from the table, `lookup: [description]`, `apply: cron/service/reconfigure`; note: "`command` is a configd action; `cron/settings/getJob` lists the ones allowed. Jobs other parts of OPNsense register (an `origin` other than `cron`) keep their `command` and `parameters` and cannot be deleted; never use `purge`. Descriptions identify a job; keep them unique. The apply answers `ok` even when cron fails to restart." Examples: "Run a job every night" (`description: routerops example`, `command:` the Task 1 command, `minutes: "30"`, `hours: "3"`), "Remove a job".
- [ ] **Step 2: Run** `make fields ID=cron_job`, `make docs`.
- [ ] **Step 3: Write the test:** jobs `routerops test one` / `two` with the Task 1 command in the plan 4c.1 Task 3 pattern; update `hours: "4"`; invalid `command: routerops.nonexistent` -> `validations` naming `job.command`; examples twice; cleanup with query.
- [ ] **Step 4-6:** run, fault check (idempotency), `make check`, verified-runs row, commit -> "Add the cron job area".

### Task 4: Syslog destination

**Files:** as Task 2 for `syslog_destination`, test `test-syslog-destination-item.yml`.

- [ ] **Step 1: Catalog entry:** `area: syslog`, `title: Syslog destination`, `key: destination`, `actions` from the table, `lookup: [description]`, `apply: syslog/service/reconfigure`; note: "Always send `transport`: the model default `udp` is not a valid option. TLS transports need `certificate`, the refid of a Trust certificate. An IP address in `hostname` must match the transport's address family. Descriptions identify a destination; keep them unique." Examples: "Send firewall logs to a collector" (`description: routerops example`, `transport: udp4`, `hostname: 10.250.1.42`, `port: "514"`, `facility: [local0]`, `level: [info, notice, warn, err, crit, alert, emerg]`), "Remove a destination".
- [ ] **Step 2: Run** `make fields ID=syslog_destination`, `make docs`.
- [ ] **Step 3: Write the test:** destinations `routerops test one` (`10.250.1.40`) and `two` (`10.250.1.41`), `transport: udp4`, in the plan 4c.1 Task 3 pattern; update `port: "1514"`; a destination without `transport` -> `validations` naming `destination.transport` (the key Task 1 recorded); invalid `transport: udp6` with `hostname: 10.250.1.40` -> `failed`; examples twice; cleanup with query.
- [ ] **Step 4-6:** run, fault check (idempotency; a copy whose missing-transport task sends `transport: udp4` must FAIL), `make check`, verified-runs row, commit -> "Add the syslog destination area".

### Task 5: Close plan 4e.1

**Files:** `docs/superpowers/plans/2026-10-17-v0-tracking.md`

- [ ] **Step 1:** Tracking row 5, facts for `docs/limits.md`: OPNsense refuses to delete `root` and the logged-in user, so `purge` on users fails; the user OTP seed is readable through the API; a user password can only be rotated with `update_write_only: always`; cron jobs other components register keep their command and cannot be deleted; the cron apply answers `ok` without checking the restart; the syslog destination model default `transport: udp` is invalid.
- [ ] **Step 2:** `make integration-reset`, run the three targets. Expected: `failed=0` each. Tracking row 4e.1 -> done; `make check`; commit -> "Close plan 4e.1".
