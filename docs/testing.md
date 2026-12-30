# Testing

| What | Command | Needs |
|---|---|---|
| Lint, sanity and unit tests | `make check` | no OPNsense |
| Integration tests | `make integration-local`, `make integration-full` | the dedicated test VM |

Integration tests run by hand against the [test VM](#test-vm), never against a production router.

## Quick start

Set `PROXMOX_HOST` in `integration.local.mk`, an untracked (gitignored) file that the Makefile includes. Then load the API key of the test VM into the key agent, in your own terminal:

```sh
make integration-unlock
```

It asks for the Bitwarden master password and keeps the API key and secret in memory for 12 hours. After that, run the tests from the repository root:

```sh
make integration-full                                           # reset the test VM, run every test
make integration-local TARGET=test-nodeexporter-general-settings # run one test, no reset
```

Once the key is loaded, a coding agent can run both without help.

## Run options

| Command | What it does |
|---|---|
| `make integration-local` | opens the tunnel, reads the API key and secret from the key agent, runs `make integration` and closes the tunnel |
| `make integration-full` | resets the test VM, then does the same as `make integration-local` |
| `make integration-reset` | resets the test VM to its snapshot |
| `make integration-gui` | opens the same tunnel and the web GUI of the test VM in your browser, and keeps the tunnel up until Ctrl+C |
| `make integration-lock` | stops the key agent before the 12 hours are over |
| `make fault` | checks that the shared test steps catch faults, see [Writing a test](#writing-a-test) |

| Variable | Effect |
|---|---|
| `TARGET` | the tests to run, as a shell glob (`TARGET='fault-*'` runs every fault-injected copy). Without it, every test runs, and the scenario playbooks (`scenario-*.yml`) run after the area tests. `TARGET=scenario-<name>` runs one scenario alone |
| `KEEP_GOING=1` | the remaining playbooks still run after one fails, and the run ends with an error |
| `OPNSENSE_SKIP_MISSING_PLUGINS=1` | a test whose catalog entry names a `plugin` ends with a skip message instead of failing when the endpoint is not found. For targets without that plugin. The test VM has every plugin installed, so leave it unset there |

## Writing a test

The steps that every item test has in common live in `tests/integration/tasks/`: `item-add.yml`, `item-update.yml`, `item-delete.yml`, `item-examples.yml` and `item-cleanup.yml`. The header of each file names the variables it reads. A test defines `opnsense_test_area`, `opnsense_test_one`, `opnsense_test_two` and `opnsense_test_change`, includes the files that fit, and adds the cases only its item type has. `test-cron-job-item.yml` is a good example to copy.

A new check counts only after it failed once against a real fault. How you prove that depends on where the check lives.

For the shared steps, run `make fault`. It copies the tests, breaks one shared step at a time, and expects the matching assert to fail. It fails when no assert notices the fault, or when something else fails. It runs `test-cron-job-item` by default (`TARGET=<test>` picks another item test) and resets the test VM at the end. A new shared step or assert needs its own fault in `tools/fault-tests.sh`.

For a check that only one test has:

1. Copy the playbook to `tests/integration/fault-<name>.yml` (gitignored) and change one wanted value.
2. Run `make integration-local TARGET=fault-<name>` and see the assert fail.
3. Delete the copy and reset the test VM with `make integration-reset`.

## Moving to a new OPNsense release

1. Update the test VM and retake its snapshot.
2. Run `make opnsense-release VERSION=<release>`. It sets `opnsense_tested` in `meta/areas.yml` (the only place you would edit by hand), regenerates the field files, the docs and the API inventory, and shows which fields changed.
3. Run `make integration-full` before you commit the result.

## Test VM

| Item | Setting |
|---|---|
| Host | a Proxmox host |
| OPNsense | latest 26.7.x, at least 26.7.6 (the interface assignment tests need it), currently 26.7.11p3 (amd64) |
| VM | VMID 9090 (`opnsense-test`), `onboot 0`, disk excluded from backups (`backup=0`) |
| WAN | `vtnet0` on `vmbr-optwan`, a bridge without a physical port: VM 10.250.0.2/30, the Proxmox host 10.250.0.1 as gateway, DNS 1.1.1.1. The host masquerades it, and the nft table `opnsense_test` lets the VM reach the internet but neither the home network nor the ISP network |
| LAN | `vtnet1` on `vmbr-optlan`, a bridge without a physical port: VM 10.250.1.1/24, the Proxmox host 10.250.1.2. DHCP is off (dhcpd and Kea not running, port 67 closed) |
| Access | the Proxmox host forbids SSH port forwarding, so `socat` forwards a local port through `ssh root@<proxmox-host> nc 10.250.1.1 443` |
| Plugins | `os-acme-client` 4.18, `os-node_exporter` 1.2, `os-mdns-repeater` 1.2, installed before the snapshot |
| API user | `ansible-test`, no shell, only the privileges listed under [API privileges](#api-privileges) |
| Snapshot | `clean`, taken with the VM shut down and the ISO ejected, after the update, the plugins and the API user |
| TLS | the VM's self-signed certificate. `OPNSENSE_VALIDATE_CERTS=false` is only for this VM |

## Tunnel and API key

This is what `make integration-local` sets up for you.

| Input | Source |
|---|---|
| `PROXMOX_HOST` | `integration.local.mk` |
| Tunnel | `socat` on `127.0.0.1:18443` (`TUNNEL_PORT`) forwards through `ssh -o BatchMode=yes root@$PROXMOX_HOST nc 10.250.1.1 443`. The connections share one SSH master (`ControlMaster=auto`, socket `~/.ssh/routerops-%C`), which closes when the run ends. The tunnel's error output goes to `build/tunnel.log`, so the run also works without a terminal |
| API key and secret | the key agent (`tools/key-agent.py`), which keeps them in memory for 12 hours. `make integration-unlock` reads the Bitwarden login item `routerops-opnsense-test` (username = key, password = secret) and locks the vault again |

The API key and secret are never printed or written to a file. While the key agent runs, every program of the same user can read the key from its socket `~/.cache/routerops-opnsense/key.sock`. Load only the key of the test VM, never one of a production router.

## Running without the key agent

Open the tunnel in one terminal:

```sh
socat TCP-LISTEN:8443,bind=127.0.0.1,reuseaddr,fork EXEC:"ssh -o BatchMode=yes root@<proxmox-host> nc 10.250.1.1 443"
```

Then run the tests from the repository root in a second one. The secret is read without echo and never lands in the shell history.

```sh
read -r "OPNSENSE_API_KEY?API key: "; read -rs "OPNSENSE_API_SECRET?API secret: "; echo
export OPNSENSE_API_KEY OPNSENSE_API_SECRET OPNSENSE_URL=https://127.0.0.1:8443 OPNSENSE_VALIDATE_CERTS=false
OPNSENSE_INTEGRATION=1 make integration TARGET=test-nodeexporter-general-settings
unset OPNSENSE_API_KEY OPNSENSE_API_SECRET OPNSENSE_URL OPNSENSE_VALIDATE_CERTS
```

`make integration` has no Proxmox access, so reset the test VM between runs on the Proxmox node: `qm rollback 9090 clean && qm start 9090`.

## API privileges

The API user gets only the privileges the tests need, read from each area's `ACL.xml`.

<!-- BEGIN privileges: generated from meta/areas.yml by make docs -->
| Test | Privilege | Source |
|---|---|---|
| `test-acme-account-item` | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) | [`AcmeClient/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/ACL/ACL.xml) |
| `test-acme-certificate-item` | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) | [`AcmeClient/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/ACL/ACL.xml) |
| `test-acme-validation-item` | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) | [`AcmeClient/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/ACL/ACL.xml) |
| `test-auth-user-item` | `page-system-usermanager` ("System: Access: Management", `api/auth/user/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-cron-job-item` | `page-system-cron` ("System: Settings: Cron", `api/cron/*`) | [`Cron/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Cron/ACL/ACL.xml) |
| `test-dnsmasq-domain-override-item` | `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) |
| `test-dnsmasq-general-settings` | `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) |
| `test-dnsmasq-host-item` | `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) |
| `test-dnsmasq-option-item` | `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) |
| `test-dnsmasq-range-item` | `page-services-dnsforwarder` ("Services: Dnsmasq DNS/DHCP: Settings", `api/dnsmasq/*`) | [`Dnsmasq/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Dnsmasq/ACL/ACL.xml) |
| `test-firewall-alias-item` | `page-firewall-alias-edit` ("Firewall: Alias: Edit", `api/firewall/alias/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-firewall-destination-nat-item` | `page-firewall-nat-portforward-edit` ("Firewall: NAT: Destination NAT", `api/firewall/d_nat/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-firewall-filter-rule-item` | `page-filter-api` ("Firewall: Rules [new]", `api/firewall/filter/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) |
| `test-firewall-one-to-one-nat-item` | `page-firewall-nat-1-1-edit` ("Firewall: NAT: 1:1", `api/firewall/one_to_one/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) |
| `test-firewall-source-nat-item` | `page-filter-snat-api` ("Firewall: NAT: Source NAT", `api/firewall/source_nat/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) |
| `test-firewall-source-nat-general-settings` | `page-filter-snat-api` ("Firewall: NAT: Source NAT", `api/firewall/source_nat/*`) | [`Firewall/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Firewall/ACL/ACL.xml) |
| `test-interfaces-assignment-item` | `page-interfaces-assignnetworkports` ("Interfaces: Assign network ports", `api/interfaces/assignment/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-interfaces-vip-item` | `page-firewall-virtualipaddress-edit` ("Interfaces: Virtual IPs: Settings", `api/interfaces/vip_settings/*`) | [`Interfaces/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/ACL/ACL.xml) |
| `test-interfaces-vlan-item` | `page-interfaces-vlan-edit` ("Interfaces: VLAN", `api/interfaces/vlan_settings/*`) | [`Interfaces/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Interfaces/ACL/ACL.xml) |
| `test-ipsec-child-item` | `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/connections/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-ipsec-connection-item` | `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/connections/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-ipsec-local-item` | `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/connections/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-ipsec-psk-item` | `page-vpn-ipsec-editkeys` ("VPN: IPsec: Edit Pre-Shared Keys", `api/ipsec/pre_shared_keys/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-ipsec-remote-item` | `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/connections/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-ipsec-vti-item` | `page-vpn-ipsec-connections` ("VPN: IPsec: Connections", `api/ipsec/vti/*`) | [`IPsec/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/IPsec/ACL/ACL.xml) |
| `test-kea-dhcpv4-general-settings` | `page-dhcp-kea-v4` ("Services: DHCP: Kea(v4)", `api/kea/dhcpv4/*`) | [`Kea/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/ACL/ACL.xml) |
| `test-kea-dhcpv4-reservation-item` | `page-dhcp-kea-v4` ("Services: DHCP: Kea(v4)", `api/kea/dhcpv4/*`) | [`Kea/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/ACL/ACL.xml) |
| `test-kea-dhcpv4-subnet-item` | `page-dhcp-kea-v4` ("Services: DHCP: Kea(v4)", `api/kea/dhcpv4/*`) | [`Kea/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Kea/ACL/ACL.xml) |
| `test-mdnsrepeater-general-settings` | `page-services-mdnsrepeater` ("Services: mDNS Repeater", `api/mdnsrepeater/*`) | [`MDNSRepeater/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/net/mdns-repeater/src/opnsense/mvc/app/models/OPNsense/MDNSRepeater/ACL/ACL.xml) |
| `test-nodeexporter-general-settings` | `page-services-nodeexporter` ("Services: Prometheus Exporter", `api/nodeexporter/*`) | [`NodeExporter/ACL/ACL.xml`](https://github.com/opnsense/plugins/blob/26.7.11/sysutils/node_exporter/src/opnsense/mvc/app/models/OPNsense/NodeExporter/ACL/ACL.xml) |
| `test-openvpn-cso-item` | `page-openvpn-csc` ("VPN: OpenVPN: Client Specific Override", `api/openvpn/client_overwrites/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-openvpn-instance-item` | `page-openvpn-instances` ("VPN: OpenVPN: Instances", `api/openvpn/instances/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-openvpn-instance-item` | `page-status-openvpn` ("Status: OpenVPN", `api/openvpn/service/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-openvpn-static-key-item` | `page-openvpn-instances` ("VPN: OpenVPN: Instances", `api/openvpn/instances/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-openvpn-static-key-item` | `page-status-openvpn` ("Status: OpenVPN", `api/openvpn/service/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-routes-static-route-item` | `page-system-staticroutes` ("System: Static Routes", `api/routes/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-routing-gateway-item` | `page-system-gateways` ("System: Gateways", `api/routing/settings/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-syslog-destination-item` | `page-diagnostics-logs-settings-targets` ("System: Settings: Logging", `api/syslog/*`) | [`Syslog/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Syslog/ACL/ACL.xml) |
| `test-trust-ca-item` | `page-system-camanager` ("System: Trust: Authorities", `api/trust/ca/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-trust-cert-item` | `page-system-certmanager` ("System: Trust: Certificates", `api/trust/cert/*`) | [`Core/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml) |
| `test-unbound-acl-item` | `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) |
| `test-unbound-forward-item` | `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) |
| `test-unbound-general-settings` | `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) |
| `test-unbound-host-alias-item` | `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) |
| `test-unbound-host-override-item` | `page-services-unbound` ("Services: Unbound", `api/unbound/*`) | [`Unbound/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Unbound/ACL/ACL.xml) |
| `test-wireguard-peer-item` | `page-wireguard-config` ("VPN: WireGuard: Configuration", `api/wireguard/client/*`) | [`Wireguard/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Wireguard/ACL/ACL.xml) |
| `test-wireguard-server-item` | `page-wireguard-config` ("VPN: WireGuard: Configuration", `api/wireguard/server/*`) | [`Wireguard/ACL/ACL.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Wireguard/ACL/ACL.xml) |
<!-- END privileges: generated from meta/areas.yml by make docs -->

## Verified releases

Every full run starts on a freshly reset test VM and runs all `test-*` and `scenario-*` playbooks.

| OPNsense | Date | Result |
|---|---|---|
| 26.7.11p3 | 30.12.2026 | all 53 plays passed |
| 26.7.9_1 | 12.11.2026 | all 45 plays passed |
| 26.7.7 | 12.11.2026 | all 45 plays passed |
