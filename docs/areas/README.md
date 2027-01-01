<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Areas

The integration tests of every item type run against OPNsense 26.7.11.

| Area | Item type | Module | Preset | Path | Plugin | Minimum OPNsense |
|---|---|---|---|---|---|---|
| [acme](acme.md) | [ACME account](acme.md#acme-account) | `item` | `acme_account` | `acmeclient/accounts` | `os-acme-client` | - |
| [acme](acme.md) | [ACME automation](acme.md#acme-automation) | `item` | `acme_automation` | `acmeclient/actions` | `os-acme-client` | - |
| [acme](acme.md) | [ACME certificate](acme.md#acme-certificate) | `item` | `acme_certificate` | `acmeclient/certificates` | `os-acme-client` | - |
| [acme](acme.md) | [ACME general](acme.md#acme-general) | `settings` | `acme_general` | `acmeclient/settings` | `os-acme-client` | - |
| [acme](acme.md) | [ACME validation](acme.md#acme-validation) | `item` | `acme_validation` | `acmeclient/validations` | `os-acme-client` | - |
| [auth](auth.md) | [Auth group](auth.md#auth-group) | `item` | `auth_group` | `auth/group` | - | - |
| [auth](auth.md) | [Auth user](auth.md#auth-user) | `item` | `auth_user` | `auth/user` | - | - |
| [cron](cron.md) | [Cron job](cron.md#cron-job) | `item` | `cron_job` | `cron/settings` | - | - |
| [dnsmasq](dnsmasq.md) | [Dnsmasq domain override](dnsmasq.md#dnsmasq-domain-override) | `item` | `dnsmasq_domain_override` | `dnsmasq/settings` | - | - |
| [dnsmasq](dnsmasq.md) | [Dnsmasq general](dnsmasq.md#dnsmasq-general) | `settings` | `dnsmasq_general` | `dnsmasq/settings` | - | - |
| [dnsmasq](dnsmasq.md) | [Dnsmasq host](dnsmasq.md#dnsmasq-host) | `item` | `dnsmasq_host` | `dnsmasq/settings` | - | - |
| [dnsmasq](dnsmasq.md) | [Dnsmasq DHCP option](dnsmasq.md#dnsmasq-dhcp-option) | `item` | `dnsmasq_option` | `dnsmasq/settings` | - | - |
| [dnsmasq](dnsmasq.md) | [Dnsmasq DHCP range](dnsmasq.md#dnsmasq-dhcp-range) | `item` | `dnsmasq_range` | `dnsmasq/settings` | - | - |
| [firewall](firewall.md) | [Firewall alias](firewall.md#firewall-alias) | `item` | `firewall_alias` | `firewall/alias` | - | - |
| [firewall](firewall.md) | [Firewall alias GeoIP URL](firewall.md#firewall-alias-geoip-url) | `settings` | `firewall_alias_geoip` | `firewall/alias` | - | - |
| [firewall](firewall.md) | [Firewall category](firewall.md#firewall-category) | `item` | `firewall_category` | `firewall/category` | - | - |
| [firewall](firewall.md) | [Firewall destination NAT](firewall.md#firewall-destination-nat) | `item` | `firewall_destination_nat` | `firewall/d_nat` | - | - |
| [firewall](firewall.md) | [Firewall filter rule](firewall.md#firewall-filter-rule) | `item` | `firewall_filter_rule` | `firewall/filter` | - | - |
| [firewall](firewall.md) | [Interface group](firewall.md#interface-group) | `item` | `firewall_group` | `firewall/group` | - | - |
| [firewall](firewall.md) | [Firewall NPT](firewall.md#firewall-npt) | `item` | `firewall_npt` | `firewall/npt` | - | - |
| [firewall](firewall.md) | [Firewall one-to-one NAT](firewall.md#firewall-one-to-one-nat) | `item` | `firewall_one_to_one_nat` | `firewall/one_to_one` | - | - |
| [firewall](firewall.md) | [Firewall source NAT rule](firewall.md#firewall-source-nat-rule) | `item` | `firewall_source_nat` | `firewall/source_nat` | - | - |
| [firewall](firewall.md) | [Firewall outbound NAT mode](firewall.md#firewall-outbound-nat-mode) | `settings` | `firewall_source_nat_general` | `firewall/source_nat` | - | - |
| [interfaces](interfaces.md) | [Assignment](interfaces.md#assignment) | `item` | `interfaces_assignment` | `interfaces/assignment` | - | 26.7.6 |
| [interfaces](interfaces.md) | [Virtual IP](interfaces.md#virtual-ip) | `item` | `interfaces_vip` | `interfaces/vip_settings` | - | - |
| [interfaces](interfaces.md) | [VLAN](interfaces.md#vlan) | `item` | `interfaces_vlan` | `interfaces/vlan_settings` | - | - |
| [ipsec](ipsec.md) | [IPsec child](ipsec.md#ipsec-child) | `item` | `ipsec_child` | `ipsec/connections` | - | - |
| [ipsec](ipsec.md) | [IPsec connection](ipsec.md#ipsec-connection) | `item` | `ipsec_connection` | `ipsec/connections` | - | - |
| [ipsec](ipsec.md) | [IPsec local authentication](ipsec.md#ipsec-local-authentication) | `item` | `ipsec_local` | `ipsec/connections` | - | - |
| [ipsec](ipsec.md) | [IPsec pre-shared key](ipsec.md#ipsec-pre-shared-key) | `item` | `ipsec_psk` | `ipsec/pre_shared_keys` | - | - |
| [ipsec](ipsec.md) | [IPsec remote authentication](ipsec.md#ipsec-remote-authentication) | `item` | `ipsec_remote` | `ipsec/connections` | - | - |
| [ipsec](ipsec.md) | [IPsec VTI](ipsec.md#ipsec-vti) | `item` | `ipsec_vti` | `ipsec/vti` | - | - |
| [kea](kea.md) | [Kea DHCPv4 general](kea.md#kea-dhcpv4-general) | `settings` | `kea_dhcpv4_general` | `kea/dhcpv4` | - | - |
| [kea](kea.md) | [DHCPv4 reservation](kea.md#dhcpv4-reservation) | `item` | `kea_dhcpv4_reservation` | `kea/dhcpv4` | - | - |
| [kea](kea.md) | [DHCPv4 subnet](kea.md#dhcpv4-subnet) | `item` | `kea_dhcpv4_subnet` | `kea/dhcpv4` | - | - |
| [mdnsrepeater](mdnsrepeater.md) | [mDNS repeater](mdnsrepeater.md#mdns-repeater) | `settings` | `mdnsrepeater_general` | `mdnsrepeater/settings` | `os-mdns-repeater` | - |
| [nodeexporter](nodeexporter.md) | [node_exporter general](nodeexporter.md#node_exporter-general) | `settings` | `nodeexporter_general` | `nodeexporter/general` | `os-node_exporter` | - |
| [openvpn](openvpn.md) | [OpenVPN client-specific override](openvpn.md#openvpn-client-specific-override) | `item` | `openvpn_cso` | `openvpn/client_overwrites` | - | - |
| [openvpn](openvpn.md) | [OpenVPN instance](openvpn.md#openvpn-instance) | `item` | `openvpn_instance` | `openvpn/instances` | - | - |
| [openvpn](openvpn.md) | [OpenVPN static key](openvpn.md#openvpn-static-key) | `item` | `openvpn_static_key` | `openvpn/instances` | - | - |
| [routes](routes.md) | [Static route](routes.md#static-route) | `item` | `routes_static_route` | `routes/routes` | - | - |
| [routing](routing.md) | [Gateway](routing.md#gateway) | `item` | `routing_gateway` | `routing/settings` | - | - |
| [routing](routing.md) | [Gateway group](routing.md#gateway-group) | `item` | `routing_gateway_group` | `routing/group_settings` | - | - |
| [syslog](syslog.md) | [Syslog destination](syslog.md#syslog-destination) | `item` | `syslog_destination` | `syslog/settings` | - | - |
| [trust](trust.md) | [Certificate authority](trust.md#certificate-authority) | `item` | `trust_ca` | `trust/ca` | - | - |
| [trust](trust.md) | [Certificate](trust.md#certificate) | `item` | `trust_cert` | `trust/cert` | - | - |
| [unbound](unbound.md) | [ACL](unbound.md#acl) | `item` | `unbound_acl` | `unbound/settings` | - | - |
| [unbound](unbound.md) | [Query forward](unbound.md#query-forward) | `item` | `unbound_forward` | `unbound/settings` | - | - |
| [unbound](unbound.md) | [Unbound general](unbound.md#unbound-general) | `settings` | `unbound_general` | `unbound/settings` | - | - |
| [unbound](unbound.md) | [Host alias](unbound.md#host-alias) | `item` | `unbound_host_alias` | `unbound/settings` | - | - |
| [unbound](unbound.md) | [Host override](unbound.md#host-override) | `item` | `unbound_host_override` | `unbound/settings` | - | - |
| [wireguard](wireguard.md) | [WireGuard peer](wireguard.md#wireguard-peer) | `item` | `wireguard_peer` | `wireguard/client` | - | - |
| [wireguard](wireguard.md) | [WireGuard server](wireguard.md#wireguard-server) | `item` | `wireguard_server` | `wireguard/server` | - | - |
