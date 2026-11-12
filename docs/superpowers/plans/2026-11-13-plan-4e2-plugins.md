# Plan 4e.2: ACME client and mDNS repeater Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Catalog entry, field file, integration test and generated section for the `os-acme-client` account, validation and certificate and the `os-mdns-repeater` settings, plus the account -> validation -> certificate scenario.

**Architecture:** No module change. ACME items update through the controllers' own `update` action (`actions.set: update`); no test ever registers an account or signs a certificate, so no CA is contacted. The mDNS repeater is a `settings` entry in the node_exporter pattern.

**Tech Stack:** as plan 4b.

**Spec:** `docs/superpowers/specs/2026-10-17-routerops-opnsense-design.md`, "Scope" (plugins tested in v0: `os-acme-client`, `os-node_exporter`, `os-mdns-repeater`) and "Module behaviour" (`write_only`, `secret_fields`). Kickoff: "ACME: `acmeclient/certificates`, `acmeclient/validations` (update through the controller's own action)". Tracking: row 4e. Depends on plan 4e.1 (`2026-11-13-plan-4e1-system.md`). Followed by plan 4e.3 (`2026-11-13-plan-4e3-api-inventory.md`). Facts: research of 13.11.2026 against `opnsense/plugins` tag 26.7.9 (`os-acme-client` 4.18, `os-mdns-repeater` 1.2, both as installed on the test VM).

## Global Constraints

- Everything from plan 4e.1's Global Constraints holds, except its test data and ids.
- No task calls `acmeclient/accounts/register`, `acmeclient/certificates/sign`, `revoke`, `automation`, `acmeclient/service/signallcerts` or `acmeclient/settings/set`; ACME stays disabled (`settings.enabled` 0), so no renewal cron job exists. Accounts use `ca: letsencrypt_test`.
- Test data is invented: accounts `routerops test one` / `two`, example `routerops example`, e-mail `acme@routerops.test`; validations `routerops test one` / `two`, example `routerops example`, DNS tokens from `ansible.builtin.password` lookups registered with `no_log: true`, example `EXAMPLE_TOKEN`; certificates `rt-test-one.routerops.test`, `rt-test-two.routerops.test`, example `rt-example.routerops.test`.
- Catalog ids and test files: `acme_account`, `acme_validation`, `acme_certificate`, `mdnsrepeater_settings`; tests `test-acme-account-item.yml`, `test-acme-validation-item.yml`, `test-acme-certificate-item.yml`, `test-mdnsrepeater-settings.yml`; scenario `scenario-acme-certificate.yml`; fragment `changelogs/fragments/areas-plugins.yml`.
- ACME settings and automations (`acmeclient/actions`) are out of scope; they stay "untested" in `docs/plugins.md`.

### API facts (26.7.9)

ACME entries: `plugin: os-acme-client`, apply `acmeclient/service/reconfigure`, model `security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml` in `opnsense/plugins`, privilege `page-services-acmeclient` "Services: ACME Client" (`api/acmeclient/*`).

| Item | path | key | actions | node |
|---|---|---|---|---|
| Account | `acmeclient/accounts` | `account` | `search` `get` `add` `update` `del` | `accounts.account` |
| Validation | `acmeclient/validations` | `validation` | `search` `get` `add` `update` `del` | `validations.validation` |
| Certificate | `acmeclient/certificates` | `certificate` | `search` `get` `add` `update` `del` | `certificates.certificate` |
| mDNS repeater | `mdnsrepeater/settings` | `mdnsrepeater` | base `get` `set` | `net/mdns-repeater/src/opnsense/mvc/app/models/OPNsense/MDNSRepeater/MDNSRepeater.xml`, root; plugin `os-mdns-repeater`; apply `mdnsrepeater/service/reconfigure`; privilege `page-services-mdnsrepeater` "Services: mDNS Repeater" (`api/mdnsrepeater/*`) |

| Fact | Consequence |
|---|---|
| No ACME item controller defines `setAction`; the inherited base `set` writes the whole model from POST key `acmeclient`; every item updates through `update/<uuid>` (`AccountsController.php:59`, `ValidationsController.php:58`, `CertificatesController.php:59`, core `ApiMutableModelControllerBase.php:392`) | `actions.set: update` in all three entries; Task 2's fault check proves a `set` copy changes nothing |
| add, update, toggle and the apply never contact a CA; `register`, `sign`, `revoke` and the renewal cron job do (`actions_acmeclient.conf:39-89`) | the tests stay offline; the notes say a certificate is issued only by `sign` or the renewal job |
| Account: `name` required, `ca` default `letsencrypt` (options include `letsencrypt_test`), `email` optional, `eab_kid`/`eab_hmac` optional, `key` (the account private key) a plain TextField; search rows `enabled`, `name`, `email`, `ca`, `statusCode`, `statusLastUpdate` (`AcmeClient.xml:124-189`, `AccountsController.php:76`) | lookup `[name]`; `secret_fields: [eab_hmac]`; never send `key`, `statusCode`, `statusLastUpdate` |
| Validation: `name` required, `method` default `dns01` (`http01`, `dns01`, `tlsalpn01`), `dns_service` default `dns_freedns`, about 272 `dns_*` provider fields, all plain TextFields that `get` returns (`dns_cf_token` at `AcmeClient.xml:635`); search rows `enabled`, `name`, `method`, `description` | lookup `[name]`; provider tokens go in `fields` and in `secret_fields` (the catalog lists the Cloudflare fields `dns_cf_token`, `dns_cf_key`, the note says to add the provider's own); the spec line naming "ACME DNS provider tokens" as write-only is corrected in Task 7 |
| Certificate: `name` required (FQDN mask), `account` and `validationMethod` required uuids of enabled items, `altNames` comma list, `keyLength` default `key_4096`, `autoRenewal` 1, `renewInterval` 60; hidden `certRefId`, `lastUpdate`, `statusCode`, `statusLastUpdate`; search rows `enabled`, `name`, `altNames`, `description`, `lastUpdate`, `statusCode`, `statusLastUpdate` (`AcmeClient.xml:193-329`, `CertificatesController.php:88`) | lookup `[name]`; never send the hidden fields |
| Certificate delete runs `acme.sh --remove` and sleeps 2 s before deleting (`CertificatesController.php:64-75`); that `--remove` stays local is unverified | Task 1 records it with the VM cut off from the internet or not; the note says so |
| No ACME delete checks references; whether the core relation validation refuses deleting an account a certificate uses is unverified | Task 1 records it; the scenario asserts the recorded behaviour |
| No unique constraint and no volatile field in `AcmeClient.xml` | descriptions/names identify items; the notes ask for unique names |
| mDNS repeater: `enabled` default 0, `enablecarp` default 0, `interfaces` multiple, required, default `lan`, `blocklist` IPv4 networks list; apply always stops, reloads the template and starts when enabled; answers `status` `ok` or `failed` (`MDNSRepeater.xml:6-22`, core `ApiMutableServiceControllerBase.php:147,186-232`) | Task 1 records whether the service starts with `[lan, wan]`; the note says every apply restarts the repeater |

## Review Focus

- An account, validation or certificate update: expect the item to change on the router, because `update` is used; a `set` would answer `saved` and change nothing (Task 2 fault check proves the difference).
- A validation whose DNS token changed on the router: expect a change with the token masked in the diff (Task 3 asserts the diff text).
- A certificate created through the module: expect no CA contact and `statusCode` unchanged from the default (Task 4 asserts `statusCode` and `lastUpdate` stay at their defaults).
- Deleting an account a certificate uses: expect the behaviour Task 1 records, asserted by the scenario (Task 6).
- The mDNS repeater with a single interface: the daemon needs two; expect the apply to answer `failed` with `status_msg`, never `changed` without a failure; Task 1 records it and Task 5 asserts it.

---

### Task 1: Live facts

**Files:** none committed; a throwaway `tests/integration/facts-plugins.yml`, deleted after the step.

- [ ] **Step 1:** After `make integration-reset`: add account `routerops facts` (`ca: letsencrypt_test`), validation `routerops facts` (`method: dns01`, `dns_service: dns_cf`, `dns_cf_token: facts`), certificate `rt-facts.routerops.test` on both; POST `acmeclient/accounts/set` with an `account` body and record that nothing changes; POST `update/<uuid>` and record the answer; GET each item and record the shape of `ca`, `dns_service`, `account`, `validationMethod`, `altNames` and the hidden fields; POST `acmeclient/service/reconfigure` and record the answer; delete the account while the certificate uses it and record the answer; delete the certificate and record the time and answer. GET `mdnsrepeater/settings/get`, set `enabled: 1`, `interfaces: lan`, apply and record the answer; then `interfaces: lan,wan`, apply and record the answer and `mdnsrepeater/service/status`. Reset the VM; delete the playbook.
- [ ] **Step 2:** If any ACME add or apply needs network access, or `mdnsrepeater` cannot start on `[lan, wan]`, stop and report to the owner.

### Task 2: ACME account

**Files:**
- Modify: `meta/areas.yml`, generated files (`make docs`), `docs/testing.md`, `docs/plugins.md` (status row)
- Create: `meta/fields/acme_account.yml`, `tests/integration/test-acme-account-item.yml`, `changelogs/fragments/areas-plugins.yml`

- [ ] **Step 1: Catalog entry** `acme_account`: `area: acmeclient`, `title: ACME account`, `module: item`, values from the tables, `actions` `search` `get` `add` `set: update` `del`, `lookup: [name]`, `secret_fields: [eab_hmac]`, `plugin: os-acme-client`, `stage: v0`, `tested: ["26.7.9"]`; note: "Adding an account does not register it with the CA; `acmeclient/accounts/register/<uuid>` does. Never send `key`, `statusCode` or `statusLastUpdate`. The account private key `key` and the EAB values are readable through the API. Names identify an account; keep them unique." Examples: "Add a Let's Encrypt staging account" (`name: routerops example`, `ca: letsencrypt_test`, `email: acme@routerops.test`), "Remove an account".
- [ ] **Step 2: Run** `make fields ID=acme_account`, `make docs`.
- [ ] **Step 3: Write the test** in the plan 4c.1 Task 3 pattern: accounts `routerops test one` / `two`; update `email: acme-two@routerops.test` and assert it on a following `state: query`; invalid `ca: routerops` -> `validations` naming `account.ca`; examples twice; cleanup with query.
- [ ] **Step 4: Run** `make integration-reset`, `make integration-local TARGET=test-acme-account-item`. Expected: `failed=0`.
- [ ] **Step 5: Fault check:** a copy with a changed idempotency value must FAIL; a copy whose area sets `actions.set: set` must FAIL the query assert after the update. Reset the VM.
- [ ] **Step 6:** Fragment `areas-plugins.yml` (`minor_changes`): "Catalog entries, field tables and integration tests for the ACME client account, validation and certificate and the mDNS repeater settings." `docs/plugins.md`: `security/acme-client` row says which items are tested. `make check`, verified-runs row, commit -> "Add the ACME account area".

### Task 3: ACME validation

**Files:** as Task 2 for `acme_validation`, test `test-acme-validation-item.yml`.

- [ ] **Step 1: Catalog entry:** `title: ACME validation`, `path: acmeclient/validations`, `key: validation`, `lookup: [name]`, `secret_fields: [dns_cf_token, dns_cf_key]`; note: "OPNsense calls this a challenge type. DNS provider credentials are plain fields that the API returns: list the ones your provider uses in `secret_fields`, as the example does for Cloudflare. Names identify a validation; keep them unique." Examples: "Validate through Cloudflare DNS" (`name: routerops example`, `method: dns01`, `dns_service: dns_cf`, `dns_cf_token: EXAMPLE_TOKEN`), "Remove a validation".
- [ ] **Step 2: Run** `make fields ID=acme_validation`, `make docs`.
- [ ] **Step 3: Write the test:** validations `routerops test one` / `two` with tokens from lookups in the plan 4c.1 Task 3 pattern; update `dns_cf_token` to a third token and assert the diff text holds none of the tokens; invalid `method: dns02` -> `validations` naming `validation.method`; examples twice with `EXAMPLE_TOKEN` replaced by a lookup; cleanup with query.
- [ ] **Step 4-6:** run, fault check (idempotency; a copy without `secret_fields` must FAIL the diff assert), `make check`, verified-runs row, commit -> "Add the ACME validation area".

### Task 4: ACME certificate

**Files:** as Task 2 for `acme_certificate`, test `test-acme-certificate-item.yml`.

- [ ] **Step 1: Catalog entry:** `title: ACME certificate`, `path: acmeclient/certificates`, `key: certificate`, `lookup: [name]`; note: "Adding a certificate does not issue it; `acmeclient/certificates/sign/<uuid>` or the renewal job (ACME enabled with auto renewal) does, and both contact the CA. `account` and `validationMethod` are uuids of enabled items. Never send `certRefId`, `lastUpdate`, `statusCode` or `statusLastUpdate`. Deleting a certificate runs `acme.sh --remove` first and takes a few seconds." The note adds: "In the examples, replace `EXAMPLE_ACCOUNT_UUID` and `EXAMPLE_VALIDATION_UUID` with the `uuid` the account and validation examples return." Examples: "Add a certificate" (`name: rt-example.routerops.test`, `altNames: [www.rt-example.routerops.test]`, `account: EXAMPLE_ACCOUNT_UUID`, `validationMethod: EXAMPLE_VALIDATION_UUID`, `description: routerops example`), "Remove a certificate".
- [ ] **Step 2: Run** `make fields ID=acme_certificate`, `make docs`.
- [ ] **Step 3: Write the test:** a first block task adds account and validation `routerops test one` and the catalog examples of both and registers the uuids; certificates `rt-test-one.routerops.test` and `rt-test-two.routerops.test` in the plan 4c.1 Task 3 pattern; after the add, query and assert `statusCode` and `lastUpdate` equal the defaults Task 1 recorded; update `renewInterval: "30"`; invalid `account: 00000000-0000-4000-8000-000000000000` -> `validations` naming `certificate.account`; examples twice with both placeholders replaced; `always`: certificates, then validations, then accounts; query all and assert gone.
- [ ] **Step 4-6:** run, fault check (idempotency), `make check`, verified-runs row, commit -> "Add the ACME certificate area".

### Task 5: mDNS repeater settings

**Files:** as Task 2 for `mdnsrepeater_settings` (`settings`), test `test-mdnsrepeater-settings.yml`.

- [ ] **Step 1: Catalog entry:** `area: mdnsrepeater`, `title: mDNS repeater`, `module: settings`, `path: mdnsrepeater/settings`, `key: mdnsrepeater`, `apply: mdnsrepeater/service/reconfigure`, model without `node`, `plugin: os-mdns-repeater`, privilege from the table; note: "The repeater needs at least two interfaces. Every apply restarts it." Example: "Repeat mDNS between two networks" (`enabled: true`, `interfaces: [lan, wan]`, `blocklist: [10.250.120.0/24]`).
- [ ] **Step 2: Run** `make fields ID=mdnsrepeater_settings`, `make docs`.
- [ ] **Step 3: Write the test** in the `test-nodeexporter-general-settings.yml` pattern: read the original settings, set `enabled: true`, `interfaces: [lan, wan]`, rerun `changed=0`, check-mode rerun; update `blocklist`; a run with `interfaces: [lan]` -> `failed` with the `status_msg` Task 1 recorded (skip the assert and note it if Task 1 recorded `ok`); invalid `blocklist: [10.250.120.0]` -> `validations` naming `mdnsrepeater.blocklist`; the example twice; restore the original settings in `always`.
- [ ] **Step 4-6:** run, fault check (idempotency), `make check`, verified-runs row, commit -> "Add the mDNS repeater settings area".

### Task 6: Scenario account -> validation -> certificate

**Files:**
- Create: `tests/integration/scenario-acme-certificate.yml`
- Modify: `docs/testing.md`

- [ ] **Step 1: Write the scenario:** add account, validation and certificate `routerops scenario` / `rt-scenario.routerops.test` on their uuids; rerun all three `changed=0`; delete the account while the certificate uses it and assert the answer Task 1 recorded (refused, or deleted with the certificate's `account` left dangling); `always`: certificate, validation, account; query all and assert gone.
- [ ] **Step 2: Run** `make integration-local TARGET=scenario-acme-certificate`. Expected: `failed=0`.
- [ ] **Step 3: Fault check:** a copy that asserts the opposite delete outcome must FAIL. Reset the VM.
- [ ] **Step 4:** `make check`; verified-runs row; commit -> "Add the ACME certificate scenario".

### Task 7: Close plan 4e.2

**Files:** `docs/superpowers/specs/2026-10-17-routerops-opnsense-design.md`, `docs/superpowers/plans/2026-10-17-v0-tracking.md`, `docs/plugins.md`

- [ ] **Step 1:** Spec, "Module behaviour": drop "ACME DNS provider tokens" from the `write_only` examples and add them to the `secret_fields` examples ("ACME DNS provider tokens, verified in `AcmeClient.xml` at 26.7.9").
- [ ] **Step 2:** `docs/plugins.md`: `net/mdns-repeater` and `security/acme-client` rows name the tested items.
- [ ] **Step 3:** Tracking row 5, facts for `docs/limits.md`: ACME items update through `update`, the base `set` rewrites the whole ACME model; the ACME account key, EAB values and DNS provider credentials are readable through the API; adding an ACME account or certificate contacts no CA; the delete outcome Task 1 recorded for an account in use; the mDNS repeater needs two interfaces and restarts on every apply.
- [ ] **Step 4:** `make integration-reset`, run the five targets. Expected: `failed=0` each. Tracking row 4e.2 -> done; `make check`; commit -> "Close plan 4e.2".
