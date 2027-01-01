# Testing

| What | Command | Needs |
|---|---|---|
| Lint, sanity and unit tests | `make check` | no OPNsense |
| Integration tests | `make integration`, `make integration-changed` | a [test firewall](#test-firewall) |

The integration tests change and delete settings. Never run them against a production router.

## Test firewall

Any OPNsense that exists only for tests will do, however you run it. It needs:

| Item | Requirement |
|---|---|
| Release | the one in `meta/release.yml`. The interface assignment tests need at least 26.7.6 |
| Interfaces | `wan` on `vtnet0`, `lan` on `vtnet1` with the address 10.250.1.1/24. The tests use these names and this network |
| DHCP server on the LAN | off |
| Plugins | `os-acme-client`, `os-mdns-repeater` and `os-node_exporter`. Without a plugin, its tests fail unless you set `OPNSENSE_SKIP_MISSING_PLUGINS=1` |
| API user | a user of its own with the [API privileges](#api-privileges) and an API key |
| Admin API key | optional, a key of `root` in `OPNSENSE_ADMIN_API_KEY` and `OPNSENSE_ADMIN_API_SECRET`. Only `check-admin-key` and `make package-versions` use it |
| Way back | a snapshot or a configuration backup from before the first run, because a failed test can leave items behind |

## Run the tests

Copy `.env.dist` to `.env` (gitignored) and fill in the URL, the API key and the secret. Set `OPNSENSE_VALIDATE_CERTS` to `true` if the test firewall has a trusted certificate. The secret lies in plain text in this file, so never put the key of a production router there.

Run the tests from the repository root:

```sh
OPNSENSE_INTEGRATION=1 make integration TARGET=test-nodeexporter-general-settings # one test
OPNSENSE_INTEGRATION=1 make integration                                           # every test
```

`OPNSENSE_INTEGRATION=1` confirms that the URL belongs to a test firewall, so it is not in the file. Every command below needs it.

The file is optional. A variable from your shell or from the command line wins over it, for example `make integration OPNSENSE_URL=https://firewall.example`.

| Command | What it does |
|---|---|
| `make integration` | runs every test, or those in `TARGET` |
| `make integration-changed` | runs only the tests your branch affects compared with `main` (`BASE=<branch>` compares with another branch). In a fork your `main` may be out of date, so fetch the original repository and use for example `BASE=upstream/main` |
| `make fault` | checks that the shared test steps catch faults, see [Writing a test](#writing-a-test) |

None of them resets the test firewall. Put your own Makefile targets, for example for a reset, in `integration.local.mk`, a gitignored file that the Makefile includes.

| Variable | Effect |
|---|---|
| `TARGET` | the tests to run: one or more names or shell globs, separated by spaces (`TARGET='fault-*'` runs every fault-injected copy). Without it, every test runs, and the scenario playbooks (`scenario-*.yml`) run after the area tests. `TARGET=scenario-<name>` runs one scenario alone |
| `KEEP_GOING=1` | the remaining playbooks still run after one fails, and the run ends with an error |
| `OPNSENSE_SKIP_MISSING_PLUGINS=1` | a test whose catalog entry names a `plugin` ends with a skip message instead of failing when the endpoint is not found. A skipped test proves nothing, so name it in the pull request |

## Which tests to run

While you work, `make integration-changed` is enough. It runs the tests for the catalog entries and test playbooks that differ from `main`. After a change to module code (`plugins/modules/`, `plugins/module_utils/`), it also runs every scenario and a fixed selection of eight area tests that together use every catalog key that changes how the modules work. Such a run takes about 5 minutes instead of about 25 for every test (sum of measured playbook times). The selection is in `tools/changed-tests.sh`, and `make changed-tests-test` checks that it still uses every such key. If a shared step (`tests/integration/tasks/`) or the tested OPNsense release changed, `make integration-changed` runs every test.

Reset the test firewall and run `make integration` before a release, for a new OPNsense release, and before you open a pull request that changes module code or adds catalog entries.

## Writing a test

`make draft-test ID=<id>` writes the start of a test for a catalog entry, with the shared steps and one case with an invalid value. Every value you need to fill in is an `undef()` with a hint. The test fails with that hint until you replace it. Remove any shared steps that do not fit the entry.

The steps that every item test has in common live in `tests/integration/tasks/`: `item-add.yml`, `item-update.yml`, `item-delete.yml`, `item-examples.yml` and `item-cleanup.yml`. The header of each file names the variables it reads. A test sets its `preset` in `module_defaults`, defines `opnsense_test_area`, `opnsense_test_one`, `opnsense_test_two` and `opnsense_test_change`, includes the files that fit, and adds the cases only its item type has. `test-unbound-forward-item.yml` is a good example to copy.

The settings tests share `settings-read.yml`, `settings-change.yml`, `settings-examples.yml` and `settings-restore.yml`. A settings test sets its `preset` the same way and defines `opnsense_test_area`, `opnsense_test_fields` (the fields to read and restore) and `opnsense_test_change` (values that differ from the original ones). Put `settings-restore.yml` in `always`, so that a failing test restores the original values too. `test-unbound-general-settings.yml` is a good example to copy.

`test-cron-job-item.yml` and `test-nodeexporter-general-settings.yml` set `path`, `key` and the other options instead of a preset. Keep them that way, because they test the modules without a preset.

A new check counts only after it failed once against a real fault. How you prove that depends on where the check lives.

For the shared steps, run `make fault`. It copies the tests, breaks one shared step at a time and expects the matching assert to fail. The run fails if no assert notices the fault, if something else fails, or if a broken settings test does not restore the original values. It runs `test-cron-job-item` and `test-unbound-general-settings` by default (`TARGET=<test>` picks other tests). Reset the test firewall afterwards. A new shared step or assert needs its own fault in `tools/fault-tests.sh`.

For a check that only one test has:

1. Copy the playbook to `tests/integration/fault-<name>.yml` (gitignored) and change one wanted value.
2. Run `make integration TARGET=fault-<name>` and see the assert fail.
3. Delete the copy and reset the test firewall.

## Moving to a new OPNsense release

1. Update the test firewall and take a new snapshot or backup.
2. Run `make opnsense-release VERSION=<release>`. It sets `opnsense_tested` in `meta/release.yml` (the only place you would edit by hand), regenerates the field files, the docs and the API inventory, and shows which fields changed.
3. Run `make package-versions`. It stores the versions of the watched packages and needs the admin key.
4. Run `make integration` before you commit the result.
5. If `make coverage-check` reports different actions for a controller, or `scenario-documented-limits` fails, OPNsense has changed a documented limit. Decide again whether the area fits, then update the catalog entry or note, `meta/uncovered.yml` and the test.
6. If `make manual-checks` names a fact, see [Facts without a test](#facts-without-a-test).

## Facts without a test

A documented fact needs a test, because a test notices a change wherever it comes from. Only a fact that no test can show goes into `meta/manual-checks.yml`, with the reason, the OPNsense folders and packages behind it, and the way to check it.

`make manual-checks` is part of `make check` and works offline. It fails when a fact is due again: a watched folder or package has changed since the release the fact was last checked on, or the tested release is a new major release. Follow the `check` field of the entry, correct the documentation if the fact no longer holds, and set `checked` to the tested release. A maintainer confirms the result in the pull request.

After you add an entry or a path, run `make manual-sources` (needs `gh`), and `make package-versions` for a new package.

A change in the FreeBSD kernel, in a package that no entry names, or in a hotfix of the same release goes unnoticed until the next major release.

## API privileges

The tests need these privileges, read from each area's `ACL.xml`.

<!-- BEGIN privileges: generated from meta/areas/ by make docs -->
| Privilege | Source | Tests |
|---|---|---|
| `page-dhcp-kea-v4` ("Services: DHCP: Kea(v4)", `api/kea/dhcpv4/*`) | [`Kea/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/ACL/ACL.xml) | `test-kea-dhcpv4-general-settings`, `test-kea-dhcpv4-reservation-item`, `test-kea-dhcpv4-subnet-item` |
| `page-diagnostics-logs-settings-targets` ("System: Settings: Logging", `api/syslog/*`) | [`Syslog/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Syslog/ACL/ACL.xml) | `test-syslog-destination-item` |
| `page-filter-api` ("Firewall: Rules", `api/firewall/filter/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) | `test-firewall-filter-rule-item` |
| `page-filter-snat-api` ("Firewall: NAT: Source NAT", `api/firewall/source_nat/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) | `test-firewall-source-nat-item`, `test-firewall-source-nat-general-settings` |
| `page-firewall-alias-edit` ("Firewall: Alias: Edit", `api/firewall/alias/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-firewall-alias-item`, `test-firewall-alias-geoip-settings` |
| `page-firewall-categories` ("Firewall: Categories", `api/firewall/category/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-firewall-category-item` |
| `page-firewall-nat-1-1-edit` ("Firewall: NAT: 1:1", `api/firewall/one_to_one/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) | `test-firewall-one-to-one-nat-item` |
| `page-firewall-nat-npt` ("Firewall: NAT: NPTv6", `api/firewall/npt/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) | `test-firewall-npt-item` |
| `page-firewall-nat-portforward-edit` ("Firewall: NAT: Destination NAT", `api/firewall/d_nat/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-firewall-destination-nat-item` |
| `page-firewall-virtualipaddress-edit` ("Interfaces: Virtual IPs: Settings", `api/interfaces/vip_settings/*`) | [`Interfaces/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/ACL/ACL.xml) | `test-interfaces-vip-item` |
| `page-interfaces-assignnetworkports` ("Interfaces: Assign network ports", `api/interfaces/assignment/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-interfaces-assignment-item` |
| `page-interfaces-groups-edit` ("Firewall: Groups", `api/firewall/group/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-firewall-group-item` |
| `page-interfaces-vlan-edit` ("Interfaces: VLAN", `api/interfaces/vlan_settings/*`) | [`Interfaces/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/ACL/ACL.xml) | `test-interfaces-vlan-item` |
| `page-openvpn-csc` ("VPN: OpenVPN: Client Specific Override", `api/openvpn/client_overwrites/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-openvpn-cso-item` |
| `page-openvpn-instances` ("VPN: OpenVPN: Instances", `api/openvpn/instances/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-openvpn-instance-item`, `test-openvpn-static-key-item` |
| `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) | [`AcmeClient/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/ACL/ACL.xml) | `test-acme-account-item`, `test-acme-automation-item`, `test-acme-certificate-item`, `test-acme-general-settings`, `test-acme-validation-item` |
| `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) | `test-dnsmasq-domain-override-item`, `test-dnsmasq-general-settings`, `test-dnsmasq-host-item`, `test-dnsmasq-option-item`, `test-dnsmasq-range-item` |
| `page-services-mdnsrepeater` ("Services: mDNS Repeater", `api/mdnsrepeater/*`) | [`MDNSRepeater/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/net/mdns-repeater/src/opnsense/mvc/app/models/OPNsense/MDNSRepeater/ACL/ACL.xml) | `test-mdnsrepeater-general-settings` |
| `page-services-nodeexporter` ("Services: Prometheus Exporter", `api/nodeexporter/*`) | [`NodeExporter/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/sysutils/node_exporter/src/opnsense/mvc/app/models/OPNsense/NodeExporter/ACL/ACL.xml) | `test-nodeexporter-general-settings` |
| `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) | `test-unbound-acl-item`, `test-unbound-forward-item`, `test-unbound-general-settings`, `test-unbound-host-alias-item`, `test-unbound-host-override-item` |
| `page-status-openvpn` ("Status: OpenVPN", `api/openvpn/service/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-openvpn-instance-item`, `test-openvpn-static-key-item` |
| `page-system-camanager` ("System: Trust: Authorities", `api/trust/ca/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-trust-ca-item` |
| `page-system-certmanager` ("System: Trust: Certificates", `api/trust/cert/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-trust-cert-item` |
| `page-system-cron` ("System: Settings: Cron", `api/cron/*`) | [`Cron/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Cron/ACL/ACL.xml) | `test-cron-job-item` |
| `page-system-gatewaygroups` ("System: Gateway Groups", `api/routing/group_settings/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-routing-gateway-group-item` |
| `page-system-gateways` ("System: Gateways", `api/routing/settings/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-routing-gateway-item` |
| `page-system-staticroutes` ("System: Static Routes", `api/routes/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-routes-static-route-item` |
| `page-system-usermanager` ("System: Access: Management", `api/auth/group/*`, `api/auth/user/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) | `test-auth-group-item`, `test-auth-user-item` |
| `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/connections/*`, `api/ipsec/vti/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) | `test-ipsec-child-item`, `test-ipsec-connection-item`, `test-ipsec-local-item`, `test-ipsec-remote-item`, `test-ipsec-vti-item` |
| `page-vpn-ipsec-editkeys` ("VPN: IPsec: Edit Pre-Shared Keys", `api/ipsec/pre_shared_keys/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) | `test-ipsec-psk-item` |
| `page-wireguard-config` ("VPN: WireGuard: Configuration", `api/wireguard/client/*`, `api/wireguard/server/*`) | [`Wireguard/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Wireguard/ACL/ACL.xml) | `test-wireguard-peer-item`, `test-wireguard-server-item` |
<!-- END privileges: generated from meta/areas/ by make docs -->

## Verified releases

Each of these runs started on a freshly reset test firewall and ran all `test-*` and `scenario-*` playbooks.

| OPNsense | Date | Result |
|---|---|---|
| 26.7.11p3 | 30.12.2026 | all 61 plays passed |
| 26.7.9_1 | 12.11.2026 | all 45 plays passed |
| 26.7.7 | 12.11.2026 | all 45 plays passed |
