# routerops.opnsense

Ansible collection for the OPNsense MVC API. It has two generic modules: `routerops.opnsense.item` for items (a cron job, a firewall alias) and `routerops.opnsense.settings` for settings pages that exist only once (the Unbound general page). You name a preset, such as `cron_job`, and pass the fields. The fields go to OPNsense as you write them, so when a new OPNsense release adds or changes a field, you only update your playbook. You don't need a new release of this collection.

Status: in development, not released yet. Until there is a release, install from Git:

```sh
ansible-galaxy collection install git+https://github.com/routerops/opnsense.git
```

## Example

This playbook adds a cron job. On the second run it changes nothing.

```yaml
- name: Manage the firewall
  hosts: localhost
  gather_facts: false
  tasks:
    - name: Run a job every night
      routerops.opnsense.item:
        url: https://fw.example
        api_key: "{{ opnsense_api_key }}"
        api_secret: "{{ opnsense_api_secret }}"
        preset: cron_job
        items:
          - fields:
              description: Nightly update check
              command: firmware changelog cron
              minutes: "30"
              hours: "3"
```

## Using the collection

- [Example playbook](docs/usage.md#start-with-the-example-playbook): an alias, a firewall rule, a DNS name and a DHCP reservation, ready to copy and adapt
- [Usage](docs/usage.md): create an API key, connect, choose the module, fix common errors
- [Areas](#find-your-preset): presets, fields and examples for each part of OPNsense
- [New OPNsense features](docs/usage.md#use-what-a-new-opnsense-release-adds): use them before this collection knows about them
- [core.md](docs/core.md) and [plugins.md](docs/plugins.md): every OPNsense API, including those without a preset

## Find your preset

Find your area in the table below and open its page. The page has the presets, the privileges the API user needs, the fields, and examples that run in the integration tests.

<!-- BEGIN areas: generated from meta/areas/ by make docs -->
| Area | Item types |
|---|---|
| [acme](docs/areas/acme.md) | [ACME account](docs/areas/acme.md#acme-account), [ACME automation](docs/areas/acme.md#acme-automation), [ACME certificate](docs/areas/acme.md#acme-certificate), [ACME general](docs/areas/acme.md#acme-general), [ACME validation](docs/areas/acme.md#acme-validation) |
| [auth](docs/areas/auth.md) | [Auth group](docs/areas/auth.md#auth-group), [Auth user](docs/areas/auth.md#auth-user) |
| [cron](docs/areas/cron.md) | [Cron job](docs/areas/cron.md#cron-job) |
| [dnsmasq](docs/areas/dnsmasq.md) | [Dnsmasq domain override](docs/areas/dnsmasq.md#dnsmasq-domain-override), [Dnsmasq general](docs/areas/dnsmasq.md#dnsmasq-general), [Dnsmasq host](docs/areas/dnsmasq.md#dnsmasq-host), [Dnsmasq DHCP option](docs/areas/dnsmasq.md#dnsmasq-dhcp-option), [Dnsmasq DHCP range](docs/areas/dnsmasq.md#dnsmasq-dhcp-range) |
| [firewall](docs/areas/firewall.md) | [Firewall alias](docs/areas/firewall.md#firewall-alias), [Firewall alias GeoIP URL](docs/areas/firewall.md#firewall-alias-geoip-url), [Firewall category](docs/areas/firewall.md#firewall-category), [Firewall destination NAT](docs/areas/firewall.md#firewall-destination-nat), [Firewall filter rule](docs/areas/firewall.md#firewall-filter-rule), [Interface group](docs/areas/firewall.md#interface-group), [Firewall NPT](docs/areas/firewall.md#firewall-npt), [Firewall one-to-one NAT](docs/areas/firewall.md#firewall-one-to-one-nat), [Firewall source NAT rule](docs/areas/firewall.md#firewall-source-nat-rule), [Firewall outbound NAT mode](docs/areas/firewall.md#firewall-outbound-nat-mode) |
| [interfaces](docs/areas/interfaces.md) | [Assignment](docs/areas/interfaces.md#assignment), [Virtual IP](docs/areas/interfaces.md#virtual-ip), [VLAN](docs/areas/interfaces.md#vlan) |
| [ipsec](docs/areas/ipsec.md) | [IPsec child](docs/areas/ipsec.md#ipsec-child), [IPsec connection](docs/areas/ipsec.md#ipsec-connection), [IPsec local authentication](docs/areas/ipsec.md#ipsec-local-authentication), [IPsec pre-shared key](docs/areas/ipsec.md#ipsec-pre-shared-key), [IPsec remote authentication](docs/areas/ipsec.md#ipsec-remote-authentication), [IPsec VTI](docs/areas/ipsec.md#ipsec-vti) |
| [kea](docs/areas/kea.md) | [Kea DHCPv4 general](docs/areas/kea.md#kea-dhcpv4-general), [DHCPv4 reservation](docs/areas/kea.md#dhcpv4-reservation), [DHCPv4 subnet](docs/areas/kea.md#dhcpv4-subnet) |
| [mdnsrepeater](docs/areas/mdnsrepeater.md) | [mDNS repeater](docs/areas/mdnsrepeater.md#mdns-repeater) |
| [nodeexporter](docs/areas/nodeexporter.md) | [node_exporter general](docs/areas/nodeexporter.md#node_exporter-general) |
| [openvpn](docs/areas/openvpn.md) | [OpenVPN client-specific override](docs/areas/openvpn.md#openvpn-client-specific-override), [OpenVPN instance](docs/areas/openvpn.md#openvpn-instance), [OpenVPN static key](docs/areas/openvpn.md#openvpn-static-key) |
| [routes](docs/areas/routes.md) | [Static route](docs/areas/routes.md#static-route) |
| [routing](docs/areas/routing.md) | [Gateway](docs/areas/routing.md#gateway), [Gateway group](docs/areas/routing.md#gateway-group) |
| [syslog](docs/areas/syslog.md) | [Syslog destination](docs/areas/syslog.md#syslog-destination) |
| [trust](docs/areas/trust.md) | [Certificate authority](docs/areas/trust.md#certificate-authority), [Certificate](docs/areas/trust.md#certificate) |
| [unbound](docs/areas/unbound.md) | [ACL](docs/areas/unbound.md#acl), [Query forward](docs/areas/unbound.md#query-forward), [Unbound general](docs/areas/unbound.md#unbound-general), [Host alias](docs/areas/unbound.md#host-alias), [Host override](docs/areas/unbound.md#host-override) |
| [wireguard](docs/areas/wireguard.md) | [WireGuard peer](docs/areas/wireguard.md#wireguard-peer), [WireGuard server](docs/areas/wireguard.md#wireguard-server) |

All item types with plugin and minimum OPNsense version: [docs/areas/README.md](docs/areas/README.md). The integration tests run against OPNsense 26.7.11.
<!-- END areas: generated from meta/areas/ by make docs -->

## Requirements and versions

The collection needs ansible-core 2.20 or later, and CI tests 2.20, 2.21 and 2.22. Releases follow SemVer: a patch release only fixes bugs, a minor release may add features and deprecations, and only a major release breaks compatibility.

## Contributing

- [CONTRIBUTING.md](CONTRIBUTING.md): set up, add an entry to the area catalog, open a pull request
- [docs/testing.md](docs/testing.md): run and write tests
- [AGENTS.md](AGENTS.md): the rules for code and docs
- [SECURITY.md](SECURITY.md): report a vulnerability

## Licence

`plugins/module_utils/` is BSD-2-Clause, everything else GPL-3.0-or-later. The texts are in `LICENSES/`, and `LICENSE` is a copy of the GPL.
