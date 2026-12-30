# routerops.opnsense

Ansible collection with two generic modules for the OPNsense MVC API: `routerops.opnsense.settings` for settings singletons and `routerops.opnsense.item` for items. You pass the API path and the fields, so when a new OPNsense release changes a field, you update your playbook and don't need a new collection release.

Status: in development, not released yet.

## Requirements and versions

The collection needs ansible-core 2.20 or later. CI tests 2.20 and 2.21. Releases follow SemVer: a patch release only fixes bugs, a minor release may add features and deprecations, and only a major release breaks compatibility. Until 1.0 a breaking change bumps the minor version.

## Areas

Each area page lists the path, key, actions, lookup and apply path a call needs, the fields the OPNsense model accepts, and example tasks that run in the integration tests.

<!-- BEGIN areas: generated from meta/areas.yml by make docs -->
| Area | Item types |
|---|---|
| [acme](docs/areas/acme.md) | [ACME account](docs/areas/acme.md#acme-account), [ACME certificate](docs/areas/acme.md#acme-certificate), [ACME validation](docs/areas/acme.md#acme-validation) |
| [auth](docs/areas/auth.md) | [Auth user](docs/areas/auth.md#auth-user) |
| [cron](docs/areas/cron.md) | [Cron job](docs/areas/cron.md#cron-job) |
| [dnsmasq](docs/areas/dnsmasq.md) | [Dnsmasq domain override](docs/areas/dnsmasq.md#dnsmasq-domain-override), [Dnsmasq general](docs/areas/dnsmasq.md#dnsmasq-general), [Dnsmasq host](docs/areas/dnsmasq.md#dnsmasq-host), [Dnsmasq DHCP option](docs/areas/dnsmasq.md#dnsmasq-dhcp-option), [Dnsmasq DHCP range](docs/areas/dnsmasq.md#dnsmasq-dhcp-range) |
| [firewall](docs/areas/firewall.md) | [Firewall alias](docs/areas/firewall.md#firewall-alias), [Firewall destination NAT](docs/areas/firewall.md#firewall-destination-nat), [Firewall filter rule](docs/areas/firewall.md#firewall-filter-rule), [Firewall one-to-one NAT](docs/areas/firewall.md#firewall-one-to-one-nat), [Firewall source NAT rule](docs/areas/firewall.md#firewall-source-nat-rule), [Firewall outbound NAT mode](docs/areas/firewall.md#firewall-outbound-nat-mode) |
| [interfaces](docs/areas/interfaces.md) | [Assignment](docs/areas/interfaces.md#assignment), [Virtual IP](docs/areas/interfaces.md#virtual-ip), [VLAN](docs/areas/interfaces.md#vlan) |
| [ipsec](docs/areas/ipsec.md) | [IPsec child](docs/areas/ipsec.md#ipsec-child), [IPsec connection](docs/areas/ipsec.md#ipsec-connection), [IPsec local authentication](docs/areas/ipsec.md#ipsec-local-authentication), [IPsec pre-shared key](docs/areas/ipsec.md#ipsec-pre-shared-key), [IPsec remote authentication](docs/areas/ipsec.md#ipsec-remote-authentication), [IPsec VTI](docs/areas/ipsec.md#ipsec-vti) |
| [kea](docs/areas/kea.md) | [Kea DHCPv4 general](docs/areas/kea.md#kea-dhcpv4-general), [DHCPv4 reservation](docs/areas/kea.md#dhcpv4-reservation), [DHCPv4 subnet](docs/areas/kea.md#dhcpv4-subnet) |
| [mdnsrepeater](docs/areas/mdnsrepeater.md) | [mDNS repeater](docs/areas/mdnsrepeater.md#mdns-repeater) |
| [nodeexporter](docs/areas/nodeexporter.md) | [node_exporter general](docs/areas/nodeexporter.md#node_exporter-general) |
| [openvpn](docs/areas/openvpn.md) | [OpenVPN client-specific override](docs/areas/openvpn.md#openvpn-client-specific-override), [OpenVPN instance](docs/areas/openvpn.md#openvpn-instance), [OpenVPN static key](docs/areas/openvpn.md#openvpn-static-key) |
| [routes](docs/areas/routes.md) | [Static route](docs/areas/routes.md#static-route) |
| [routing](docs/areas/routing.md) | [Gateway](docs/areas/routing.md#gateway) |
| [syslog](docs/areas/syslog.md) | [Syslog destination](docs/areas/syslog.md#syslog-destination) |
| [trust](docs/areas/trust.md) | [Certificate authority](docs/areas/trust.md#certificate-authority), [Certificate](docs/areas/trust.md#certificate) |
| [unbound](docs/areas/unbound.md) | [ACL](docs/areas/unbound.md#acl), [Query forward](docs/areas/unbound.md#query-forward), [Unbound general](docs/areas/unbound.md#unbound-general), [Host alias](docs/areas/unbound.md#host-alias), [Host override](docs/areas/unbound.md#host-override) |
| [wireguard](docs/areas/wireguard.md) | [WireGuard peer](docs/areas/wireguard.md#wireguard-peer), [WireGuard server](docs/areas/wireguard.md#wireguard-server) |

All item types with plugin, version and stage: [docs/areas/README.md](docs/areas/README.md). The integration tests run against OPNsense 26.7.11.
<!-- END areas: generated from meta/areas.yml by make docs -->

[docs/core.md](docs/core.md) lists every API controller of OPNsense core, and [docs/plugins.md](docs/plugins.md) those of the plugins, whether or not the area catalog covers them.

## Licence

`plugins/module_utils/` is BSD-2-Clause, everything else GPL-3.0-or-later. See `LICENSES/`.
