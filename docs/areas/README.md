<!-- Generated from meta/areas.yml by make docs; do not edit. -->
# Areas

The integration tests of every item type run against OPNsense 26.7.11.

| Area | Item type | Module | Path | Plugin | Minimum OPNsense | Stage |
|---|---|---|---|---|---|---|
| [acme](acme.md) | [ACME account](acme.md#acme-account) | `item` | `acmeclient/accounts` | `os-acme-client` | - | v0 |
| [acme](acme.md) | [ACME certificate](acme.md#acme-certificate) | `item` | `acmeclient/certificates` | `os-acme-client` | - | v0 |
| [acme](acme.md) | [ACME validation](acme.md#acme-validation) | `item` | `acmeclient/validations` | `os-acme-client` | - | v0 |
| [auth](auth.md) | [Auth user](auth.md#auth-user) | `item` | `auth/user` | - | - | v0 |
| [cron](cron.md) | [Cron job](cron.md#cron-job) | `item` | `cron/settings` | - | - | v0 |
| [dnsmasq](dnsmasq.md) | [Dnsmasq domain override](dnsmasq.md#dnsmasq-domain-override) | `item` | `dnsmasq/settings` | - | - | v0 |
| [dnsmasq](dnsmasq.md) | [Dnsmasq general](dnsmasq.md#dnsmasq-general) | `settings` | `dnsmasq/settings` | - | - | v0 |
| [dnsmasq](dnsmasq.md) | [Dnsmasq host](dnsmasq.md#dnsmasq-host) | `item` | `dnsmasq/settings` | - | - | v0 |
| [dnsmasq](dnsmasq.md) | [Dnsmasq DHCP option](dnsmasq.md#dnsmasq-dhcp-option) | `item` | `dnsmasq/settings` | - | - | v0 |
| [dnsmasq](dnsmasq.md) | [Dnsmasq DHCP range](dnsmasq.md#dnsmasq-dhcp-range) | `item` | `dnsmasq/settings` | - | - | v0 |
| [firewall](firewall.md) | [Firewall alias](firewall.md#firewall-alias) | `item` | `firewall/alias` | - | - | v0 |
| [firewall](firewall.md) | [Firewall destination NAT](firewall.md#firewall-destination-nat) | `item` | `firewall/d_nat` | - | - | v0 |
| [firewall](firewall.md) | [Firewall filter rule](firewall.md#firewall-filter-rule) | `item` | `firewall/filter` | - | - | v0 |
| [firewall](firewall.md) | [Firewall one-to-one NAT](firewall.md#firewall-one-to-one-nat) | `item` | `firewall/one_to_one` | - | - | v0 |
| [firewall](firewall.md) | [Firewall source NAT rule](firewall.md#firewall-source-nat-rule) | `item` | `firewall/source_nat` | - | - | v0 |
| [firewall](firewall.md) | [Firewall outbound NAT mode](firewall.md#firewall-outbound-nat-mode) | `settings` | `firewall/source_nat` | - | - | v0 |
| [interfaces](interfaces.md) | [Assignment](interfaces.md#assignment) | `item` | `interfaces/assignment` | - | 26.7.6 | v0 |
| [interfaces](interfaces.md) | [Virtual IP](interfaces.md#virtual-ip) | `item` | `interfaces/vip_settings` | - | - | v0 |
| [interfaces](interfaces.md) | [VLAN](interfaces.md#vlan) | `item` | `interfaces/vlan_settings` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec child](ipsec.md#ipsec-child) | `item` | `ipsec/connections` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec connection](ipsec.md#ipsec-connection) | `item` | `ipsec/connections` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec local authentication](ipsec.md#ipsec-local-authentication) | `item` | `ipsec/connections` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec pre-shared key](ipsec.md#ipsec-pre-shared-key) | `item` | `ipsec/pre_shared_keys` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec remote authentication](ipsec.md#ipsec-remote-authentication) | `item` | `ipsec/connections` | - | - | v0 |
| [ipsec](ipsec.md) | [IPsec VTI](ipsec.md#ipsec-vti) | `item` | `ipsec/vti` | - | - | v0 |
| [kea](kea.md) | [Kea DHCPv4 general](kea.md#kea-dhcpv4-general) | `settings` | `kea/dhcpv4` | - | - | v0 |
| [kea](kea.md) | [DHCPv4 reservation](kea.md#dhcpv4-reservation) | `item` | `kea/dhcpv4` | - | - | v0 |
| [kea](kea.md) | [DHCPv4 subnet](kea.md#dhcpv4-subnet) | `item` | `kea/dhcpv4` | - | - | v0 |
| [mdnsrepeater](mdnsrepeater.md) | [mDNS repeater](mdnsrepeater.md#mdns-repeater) | `settings` | `mdnsrepeater/settings` | `os-mdns-repeater` | - | v0 |
| [nodeexporter](nodeexporter.md) | [node_exporter general](nodeexporter.md#node_exporter-general) | `settings` | `nodeexporter/general` | `os-node_exporter` | - | v0 |
| [openvpn](openvpn.md) | [OpenVPN client-specific override](openvpn.md#openvpn-client-specific-override) | `item` | `openvpn/client_overwrites` | - | - | v0 |
| [openvpn](openvpn.md) | [OpenVPN instance](openvpn.md#openvpn-instance) | `item` | `openvpn/instances` | - | - | v0 |
| [openvpn](openvpn.md) | [OpenVPN static key](openvpn.md#openvpn-static-key) | `item` | `openvpn/instances` | - | - | v0 |
| [routes](routes.md) | [Static route](routes.md#static-route) | `item` | `routes/routes` | - | - | v0 |
| [routing](routing.md) | [Gateway](routing.md#gateway) | `item` | `routing/settings` | - | - | v0 |
| [syslog](syslog.md) | [Syslog destination](syslog.md#syslog-destination) | `item` | `syslog/settings` | - | - | v0 |
| [trust](trust.md) | [Certificate authority](trust.md#certificate-authority) | `item` | `trust/ca` | - | - | v0 |
| [trust](trust.md) | [Certificate](trust.md#certificate) | `item` | `trust/cert` | - | - | v0 |
| [unbound](unbound.md) | [ACL](unbound.md#acl) | `item` | `unbound/settings` | - | - | v0 |
| [unbound](unbound.md) | [Query forward](unbound.md#query-forward) | `item` | `unbound/settings` | - | - | v0 |
| [unbound](unbound.md) | [Unbound general](unbound.md#unbound-general) | `settings` | `unbound/settings` | - | - | v0 |
| [unbound](unbound.md) | [Host alias](unbound.md#host-alias) | `item` | `unbound/settings` | - | - | v0 |
| [unbound](unbound.md) | [Host override](unbound.md#host-override) | `item` | `unbound/settings` | - | - | v0 |
| [wireguard](wireguard.md) | [WireGuard peer](wireguard.md#wireguard-peer) | `item` | `wireguard/client` | - | - | v0 |
| [wireguard](wireguard.md) | [WireGuard server](wireguard.md#wireguard-server) | `item` | `wireguard/server` | - | - | v0 |
