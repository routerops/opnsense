<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `acme`

## ACME account

Module: `routerops.opnsense.item`, preset: `acme_account`. The API user needs the privilege "Services: ACME Client" (`page-services-acmeclient`). Install the plugin `os-acme-client`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a Let's Encrypt staging account
  routerops.opnsense.item:
    preset: acme_account
    items:
      - fields:
          name: "routerops example"
          ca: "letsencrypt_test"
          email: "acme@routerops.test"

- name: Remove an account
  routerops.opnsense.item:
    preset: acme_account
    items:
      - fields:
          name: "routerops example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Adding an account does not register it with the CA. `acmeclient/accounts/register/<uuid>` does that. Never send `key`, `statusCode` or `statusLastUpdate`. The API returns the account private key `key` and the EAB values.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `accounts.account` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `id` | |  |  | UniqueIdField |
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `description` | |  |  | TextField |
| `email` | |  |  | EmailField |
| `ca` | | `letsencrypt` | `buypass`, `buypass_test`, `google`, `google_test`, `letsencrypt`, `letsencrypt_test`, `sslcom`, `zerossl`, `custom` | OptionField |
| `custom_ca` | |  |  | TextField |
| `eab_kid` | |  |  | TextField |
| `eab_hmac` (secret) | |  |  | TextField |
| `key` (secret) | |  |  | TextField |
| `statusCode` | | `100` |  | IntegerField |
| `statusLastUpdate` | |  |  | IntegerField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `acmeclient/accounts` | the API controller |
| `key` | `account` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `update`, del: `del` | the API action names |
| `secret_fields` | `key`, `eab_hmac` | fields the module hides in its output |
| `apply` | `acmeclient/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## ACME automation

Module: `routerops.opnsense.item`, preset: `acme_automation`. The API user needs the privilege "Services: ACME Client" (`page-services-acmeclient`). Install the plugin `os-acme-client`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Restart the web interface after a renewal
  routerops.opnsense.item:
    preset: acme_automation
    items:
      - fields:
          name: "routerops example"
          type: "configd_restart_gui"
          description: "routerops example"

- name: Remove an automation
  routerops.opnsense.item:
    preset: acme_automation
    items:
      - fields:
          name: "routerops example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

An automation runs after OPNsense issued or renewed a certificate that names it in `restartActions`, which takes the uuid of the automation. The API returns the passwords and tokens.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `actions.action` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `id` | |  |  | UniqueIdField |
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `description` | |  |  | TextField |
| `type` | yes |  | `configd_restart_gui`, `configd_restart_haproxy`, `configd_restart_nginx`, `configd_reload_caddy`, `configd_upload_sftp`, `configd_remote_ssh`, `acme_fritzbox`, `acme_panos`, `acme_proxmoxbs`, `acme_proxmoxve`, `acme_ruckus`, `acme_vault`, `acme_synology_dsm`, `acme_truenas`, `acme_truenas_ws`, `acme_truenas_websocat`, `acme_zyxel_gs1900`, `acme_unifi`, `acme_jetkvm`, `configd_generic` | OptionField |
| `sftp_host` | |  |  | TextField |
| `sftp_host_key` | |  |  | TextField |
| `sftp_port` | | `22` |  | IntegerField |
| `sftp_user` | |  |  | TextField |
| `sftp_identity_type` | |  | `ecdsa`, `rsa`, `ed25519` | OptionField |
| `sftp_remote_path` | |  |  | TextField |
| `sftp_chgrp` | |  |  | TextField |
| `sftp_chmod` | |  |  | TextField |
| `sftp_chmod_key` | |  |  | TextField |
| `sftp_modtime` | | `0` |  | BooleanField |
| `sftp_filename_cert` | |  |  | TextField |
| `sftp_filename_key` | |  |  | TextField |
| `sftp_filename_ca` | |  |  | TextField |
| `sftp_filename_fullchain` | |  |  | TextField |
| `remote_ssh_host` | |  |  | TextField |
| `remote_ssh_host_key` | |  |  | TextField |
| `remote_ssh_port` | | `22` |  | IntegerField |
| `remote_ssh_user` | |  |  | TextField |
| `remote_ssh_identity_type` | |  | `ecdsa`, `rsa`, `ed25519` | OptionField |
| `remote_ssh_command` | |  |  | TextField |
| `configd` | |  |  | ConfigdActionsField |
| `configd_generic_command` | |  |  | ConfigdActionsField |
| `acme_synology_dsm_hostname` | |  |  | HostnameField |
| `acme_synology_dsm_port` | | `5000` |  | PortField |
| `acme_synology_dsm_scheme` | | `http` | `http`, `https` | OptionField |
| `acme_synology_dsm_username` | |  |  | TextField |
| `acme_synology_dsm_password` (secret) | |  |  | TextField |
| `acme_synology_dsm_create` | | `1` |  | BooleanField |
| `acme_synology_dsm_deviceid` (secret) | |  |  | TextField |
| `acme_synology_dsm_devicename` | |  |  | TextField |
| `acme_synology_dsm_otpcode` (secret) | |  |  | TextField |
| `acme_fritzbox_url` | |  |  | TextField |
| `acme_fritzbox_username` | |  |  | TextField |
| `acme_fritzbox_password` (secret) | |  |  | TextField |
| `acme_panos_username` | |  |  | TextField |
| `acme_panos_password` (secret) | |  |  | TextField |
| `acme_panos_host` | |  |  | TextField |
| `acme_proxmoxve_user` | | `root` |  | TextField |
| `acme_proxmoxve_server` | |  |  | TextField |
| `acme_proxmoxve_port` | | `8006` |  | PortField |
| `acme_proxmoxve_nodename` | |  |  | TextField |
| `acme_proxmoxve_realm` | | `pam` |  | TextField |
| `acme_proxmoxve_tokenid` | | `acme` |  | TextField |
| `acme_proxmoxve_tokenkey` (secret) | |  |  | TextField |
| `acme_proxmoxbs_user` | | `root` |  | TextField |
| `acme_proxmoxbs_server` | |  |  | TextField |
| `acme_proxmoxbs_port` | | `8007` |  | PortField |
| `acme_proxmoxbs_nodename` | | `localhost` |  | TextField |
| `acme_proxmoxbs_realm` | | `pam` |  | TextField |
| `acme_proxmoxbs_tokenid` | | `acme` |  | TextField |
| `acme_proxmoxbs_tokenkey` (secret) | |  |  | TextField |
| `acme_ruckus_host` | |  |  | HostnameField |
| `acme_ruckus_user` | |  |  | TextField |
| `acme_ruckus_pass` (secret) | |  |  | TextField |
| `acme_truenas_apikey` (secret) | |  |  | TextField |
| `acme_truenas_hostname` | | `localhost` |  | HostnameField |
| `acme_truenas_scheme` | | `http` | `http`, `https` | OptionField |
| `acme_truenas_ws_apikey` (secret) | |  |  | TextField |
| `acme_truenas_ws_hostname` | | `localhost` |  | HostnameField |
| `acme_truenas_ws_protocol` | | `ws` | `ws`, `wss` | OptionField |
| `acme_truenas_websocat_apikey` (secret) | |  |  | TextField |
| `acme_truenas_websocat_hostname` | | `localhost` |  | HostnameField |
| `acme_truenas_websocat_protocol` | | `ws` | `ws`, `wss` | OptionField |
| `acme_truenas_websocat_port` | | `80` |  | IntegerField |
| `acme_truenas_websocat_update_ftp` | | `no` | `no`, `yes` | OptionField |
| `acme_truenas_websocat_update_apps` | | `no` | `no`, `yes` | OptionField |
| `acme_truenasws_apikey` (secret) | |  |  | TextField |
| `acme_truenasws_hostname` | | `localhost` |  | HostnameField |
| `acme_truenasws_protocol` | | `ws` | `ws`, `wss` | OptionField |
| `acme_unifi_keystore` | | `/usr/local/share/java/unifi/data/keystore` |  | TextField |
| `acme_vault_url` | |  |  | TextField |
| `acme_vault_prefix` | | `acme` |  | TextField |
| `acme_vault_token` (secret) | |  |  | TextField |
| `acme_vault_kvv2` | | `1` |  | BooleanField |
| `acme_zyxel_gs1900_host` | |  |  | HostnameField |
| `acme_zyxel_gs1900_user` | | `admin` |  | TextField |
| `acme_zyxel_gs1900_password` (secret) | |  |  | TextField |
| `acme_zyxel_gs1900_insecure` | | `0` |  | BooleanField |
| `acme_zyxel_gs1900_reboot` | | `0` |  | BooleanField |
| `acme_jetkvm_host` | |  |  | HostnameField |
| `acme_jetkvm_user` | | `root` |  | TextField |
| `acme_jetkvm_port` | | `22` |  | PortField |
| `acme_jetkvm_reboot` | | `1` |  | BooleanField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `acmeclient/actions` | the API controller |
| `key` | `action` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `update`, del: `del` | the API action names |
| `secret_fields` | the 14 fields marked "(secret)" above | fields the module hides in its output |
| `apply` | `acmeclient/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## ACME certificate

Module: `routerops.opnsense.item`, preset: `acme_certificate`. The API user needs the privilege "Services: ACME Client" (`page-services-acmeclient`). Install the plugin `os-acme-client`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a certificate
  routerops.opnsense.item:
    preset: acme_certificate
    items:
      - fields:
          name: "rt-example.routerops.test"
          altNames: ["www.rt-example.routerops.test"]
          account: "EXAMPLE_ACCOUNT_UUID"
          validationMethod: "EXAMPLE_VALIDATION_UUID"
          description: "routerops example"

- name: Remove a certificate
  routerops.opnsense.item:
    preset: acme_certificate
    items:
      - fields:
          name: "rt-example.routerops.test"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

Adding a certificate does not issue it. `acmeclient/certificates/sign/<uuid>` issues it, and so does the renewal job (ACME enabled with auto renewal). Both contact the CA. `account` and `validationMethod` take the uuid of an enabled account and an enabled validation. Never send `certRefId`, `lastUpdate`, `statusCode` or `statusLastUpdate`. Deleting a certificate runs `acme.sh --remove` first and takes a few seconds. OPNsense deletes an account even while a certificate uses it, and the certificate's `account` is then empty. In the examples, replace `EXAMPLE_ACCOUNT_UUID` and `EXAMPLE_VALIDATION_UUID` with the `uuid` values that the account and validation examples return.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `certificates.certificate` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `id` | |  |  | UniqueIdField |
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `description` | |  |  | TextField |
| `altNames` | |  |  | CSVListField, multiple |
| `account` | yes |  |  | ModelRelationField |
| `validationMethod` | yes |  |  | ModelRelationField |
| `keyLength` | | `key_4096` | `key_2048`, `key_3072`, `key_4096`, `key_ec256`, `key_ec384` | OptionField |
| `ocsp` | | `0` |  | BooleanField |
| `profile` | |  |  | TextField |
| `restartActions` | |  |  | ModelRelationField, multiple |
| `autoRenewal` | | `1` |  | BooleanField |
| `renewInterval` | | `60` |  | IntegerField |
| `aliasmode` | | `none` | `none`, `automatic`, `domain`, `challenge` | OptionField |
| `domainalias` | |  |  | TextField |
| `challengealias` | |  |  | TextField |
| `certRefId` | |  |  | TextField |
| `lastUpdate` | |  |  | IntegerField |
| `statusCode` | | `100` |  | IntegerField |
| `statusLastUpdate` | |  |  | IntegerField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `acmeclient/certificates` | the API controller |
| `key` | `certificate` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `update`, del: `del` | the API action names |
| `apply` | `acmeclient/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## ACME general

Module: `routerops.opnsense.settings`, preset: `acme_general`. The API user needs the privilege "Services: ACME Client" (`page-services-acmeclient`). Install the plugin `os-acme-client`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Enable the ACME client with automatic renewal
  routerops.opnsense.settings:
    preset: acme_general
    fields:
      enabled: true
      autoRenewal: true
```

Put your own values under `fields`, and list only the fields you want to manage.

### Good to know

Automatic renewal needs a cron job, and saving `enabled` and `autoRenewal` does not create it. A POST to `acmeclient/settings/fetchCronIntegration` creates the cron job, or removes it after you turn off one of the two. OPNsense stores the uuid of the cron job in `UpdateCron`, so never send that field.

### Fields

Fields you leave out keep their value. The list comes from `settings` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml).

| Field | Default | Values | Type |
|---|---|---|---|
| `enabled` | `0` |  | BooleanField |
| `autoRenewal` | `1` |  | BooleanField |
| `UpdateCron` |  |  | ModelRelationField |
| `environment` | `prod` | `prod`, `stg` | OptionField |
| `challengePort` | `43580` |  | PortField |
| `TLSchallengePort` | `43581` |  | PortField |
| `restartTimeout` | `600` |  | IntegerField |
| `haproxyIntegration` | `0` |  | BooleanField |
| `haproxyAclRef` |  |  | ModelRelationField |
| `haproxyActionRef` |  |  | ModelRelationField |
| `haproxyServerRef` |  |  | ModelRelationField |
| `haproxyBackendRef` |  |  | ModelRelationField |
| `logLevel` | `normal` | `normal`, `extended`, `debug`, `debug2`, `debug3` | OptionField |
| `showIntro` | `1` |  | BooleanField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `acmeclient/settings` | the API controller |
| `key` | `acmeclient.settings` | the name under which its answers hold the data |
| `apply` | `acmeclient/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |

## ACME validation

Module: `routerops.opnsense.item`, preset: `acme_validation`. The API user needs the privilege "Services: ACME Client" (`page-services-acmeclient`). Install the plugin `os-acme-client`. [Usage](../usage.md) shows how to connect.

```yaml
- name: Validate through Cloudflare DNS
  routerops.opnsense.item:
    preset: acme_validation
    items:
      - fields:
          name: "routerops example"
          method: "dns01"
          dns_service: "dns_cf"
          dns_cf_token: "EXAMPLE_TOKEN"

- name: Remove a validation
  routerops.opnsense.item:
    preset: acme_validation
    items:
      - fields:
          name: "routerops example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

OPNsense calls this a challenge type. The API returns the credentials of the DNS providers as plain fields. The preset hides all of them. If a new OPNsense release adds a provider, list its credentials in `secret_fields` yourself.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `validations.validation` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `id` | |  |  | UniqueIdField |
| `enabled` | | `1` |  | BooleanField |
| `name` | yes |  |  | TextField |
| `description` | |  |  | TextField |
| `method` | | `dns01` | `http01`, `dns01`, `tlsalpn01` | OptionField |
| `http_service` | | `opnsense` | `opnsense`, `haproxy` | OptionField |
| `http_opn_autodiscovery` | | `1` |  | BooleanField |
| `http_opn_interface` | |  |  | InterfaceField |
| `http_opn_ipaddresses` | |  |  | CSVListField, multiple |
| `http_haproxyInject` | | `1` |  | BooleanField |
| `http_haproxyFrontends` | |  |  | ModelRelationField, multiple |
| `tlsalpn_service` | | `acme` | `acme` | OptionField |
| `tlsalpn_acme_autodiscovery` | | `1` |  | BooleanField |
| `tlsalpn_acme_interface` | |  |  | InterfaceField |
| `tlsalpn_acme_ipaddresses` | |  |  | CSVListField, multiple |
| `dns_service` | | `dns_freedns` | `dns_1984hosting`, `dns_acmedns`, `dns_acmeproxy`, `dns_active24`, `dns_ad`, `dns_ali`, `dns_kas`, `dns_arvan`, `dns_artfiles`, `dns_aurora`, `dns_autodns`, `dns_aws`, `dns_azure`, `dns_bhosted`, `dns_bunny`, `dns_cloudns`, `dns_cf`, `dns_cx`, `dns_cn`, `dns_conoha`, `dns_constellix`, `dns_cpanel`, `dns_cyon`, `dns_ddnss`, `dns_desec`, `dns_dgon`, `dns_da`, `dns_dnsexit`, `dns_dnshome`, `dns_dnsimple`, `dns_dnsmint`, `dns_dnsservices`, `dns_domeneshop`, `dns_me`, `dns_dp`, `dns_doapi`, `dns_do`, `dns_dreamhost`, `dns_duckdns`, `dns_dyn`, `dns_dynu`, `dns_dynv6`, `dns_easydns`, `dns_edgecenter`, `dns_euserv`, `dns_exoscale`, `dns_fornex`, `dns_freedns`, `dns_freemyip`, `dns_gandi_livedns`, `dns_gcore`, `dns_gd`, `dns_gcloud`, `dns_googledomains`, `dns_gdnsdk`, `dns_hetzner`, `dns_hetznercloud`, `dns_hexonet`, `dns_hostingde`, `dns_hostinger`, `dns_he`, `dns_he_ddns`, `dns_infoblox`, `dns_infomaniak`, `dns_internetbs`, `dns_inwx`, `dns_ionos`, `dns_ipv64`, `dns_ispconfig`, `dns_jd`, `dns_joker`, `dns_kinghost`, `dns_knot`, `dns_leaseweb`, `dns_lexicon`, `dns_limacity`, `dns_linode`, `dns_linode_v4`, `dns_loopia`, `dns_lua`, `dns_miab`, `dns_mijnhost`, `dns_mydnsjp`, `dns_myloc`, `dns_mythic_beasts`, `dns_namecom`, `dns_namecheap`, `dns_namesilo`, `dns_nederhost`, `dns_netcup`, `dns_nic`, `dns_njalla`, `dns_nsone`, `dns_nsupdate`, `dns_online`, `dns_openprovider_rest`, `dns_opnsense`, `dns_oci`, `dns_ovh`, `dns_pdns`, `dns_pleskxml`, `dns_pointhq`, `dns_porkbun`, `dns_rackspace`, `dns_rage4`, `dns_rcode0`, `dns_regru`, `dns_scaleway`, `dns_schlundtech`, `dns_selectel`, `dns_selfhost`, `dns_servercow`, `dns_simply`, `dns_spaceship`, `dns_technitium`, `dns_timeweb`, `dns_transip`, `dns_udr`, `dns_unoeuro`, `dns_variomedia`, `dns_vscale`, `dns_vultr`, `dns_websupport`, `dns_wedos`, `dns_world4you`, `dns_yandex`, `dns_zilore`, `dns_zone`, `dns_zoneedit`, `dns_zonomi` | OptionField |
| `dns_sleep` | | `0` |  | IntegerField |
| `dns_active24_api_key` (secret) | |  |  | TextField |
| `dns_active24_api_secret` (secret) | |  |  | TextField |
| `dns_ad_key` (secret) | |  |  | TextField |
| `dns_ali_key` (secret) | |  |  | TextField |
| `dns_ali_secret` (secret) | |  |  | TextField |
| `dns_autodns_user` | |  |  | TextField |
| `dns_autodns_password` (secret) | |  |  | TextField |
| `dns_autodns_context` | |  |  | TextField |
| `dns_aws_id` | |  |  | TextField |
| `dns_aws_secret` (secret) | |  |  | TextField |
| `dns_azuredns_subscriptionid` | |  |  | TextField |
| `dns_azuredns_tenantid` | |  |  | TextField |
| `dns_azuredns_appid` | |  |  | TextField |
| `dns_azuredns_clientsecret` (secret) | |  |  | TextField |
| `dns_azuredns_managedidentity` | | `0` |  | BooleanField |
| `dns_bhosted_user` | |  |  | TextField |
| `dns_bhosted_password` (secret) | |  |  | TextField |
| `dns_bhosted_ttl` | |  |  | TextField |
| `dns_bhosted_sld` | |  |  | TextField |
| `dns_bhosted_tld` | |  |  | TextField |
| `dns_bunny_api_key` (secret) | |  |  | TextField |
| `dns_cf_email` | |  |  | TextField |
| `dns_cf_key` (secret) | |  |  | TextField |
| `dns_cf_token` (secret) | |  |  | TextField |
| `dns_cf_account_id` | |  |  | TextField |
| `dns_cf_zone_id` | |  |  | TextField |
| `dns_cloudns_auth_id` | |  |  | TextField |
| `dns_cloudns_sub_auth_id` | |  |  | TextField |
| `dns_cloudns_auth_password` (secret) | |  |  | TextField |
| `dns_cx_key` (secret) | |  |  | TextField |
| `dns_cx_secret` (secret) | |  |  | TextField |
| `dns_cyon_user` | |  |  | TextField |
| `dns_cyon_password` (secret) | |  |  | TextField |
| `dns_da_key` (secret) | |  |  | TextField |
| `dns_da_insecure` | | `1` |  | BooleanField |
| `dns_ddnss_token` (secret) | |  |  | TextField |
| `dns_dgon_key` (secret) | |  |  | TextField |
| `dns_dnsexit_auth_user` | |  |  | TextField |
| `dns_dnsexit_auth_pass` (secret) | |  |  | TextField |
| `dns_dnsexit_api` (secret) | |  |  | TextField |
| `dns_dnshome_password` (secret) | |  |  | TextField |
| `dns_dnshome_subdomain` | |  |  | TextField |
| `dns_dnsimple_token` (secret) | |  |  | TextField |
| `dns_dnsservices_user` | |  |  | TextField |
| `dns_dnsservices_password` (secret) | |  |  | TextField |
| `dns_doapi_token` (secret) | |  |  | TextField |
| `dns_do_pid` | |  |  | TextField |
| `dns_do_password` (secret) | |  |  | TextField |
| `dns_domeneshop_token` (secret) | |  |  | TextField |
| `dns_domeneshop_secret` (secret) | |  |  | TextField |
| `dns_dp_id` | |  |  | TextField |
| `dns_dp_key` (secret) | |  |  | TextField |
| `dns_dh_key` (secret) | |  |  | TextField |
| `dns_duckdns_token` (secret) | |  |  | TextField |
| `dns_dyn_customer` | |  |  | TextField |
| `dns_dyn_user` | |  |  | TextField |
| `dns_dyn_password` (secret) | |  |  | TextField |
| `dns_dynu_clientid` | |  |  | TextField |
| `dns_dynu_secret` (secret) | |  |  | TextField |
| `dns_freedns_user` | |  |  | TextField |
| `dns_freedns_password` (secret) | |  |  | TextField |
| `dns_freemyip_token` (secret) | |  |  | TextField |
| `dns_fornex_api_key` (secret) | |  |  | TextField |
| `dns_gandi_livedns_key` (secret) | |  |  | TextField |
| `dns_gandi_livedns_token` (secret) | |  |  | TextField |
| `dns_gcloud_key` (secret) | |  |  | TextField |
| `dns_gcore_token` (secret) | |  |  | TextField |
| `dns_googledomains_access_token` (secret) | |  |  | TextField |
| `dns_googledomains_zone` | |  |  | TextField |
| `dns_gd_key` (secret) | |  |  | TextField |
| `dns_gd_secret` (secret) | |  |  | TextField |
| `dns_hostingde_server` | |  |  | TextField |
| `dns_hostingde_apiKey` (secret) | |  |  | TextField |
| `dns_hostinger_token` (secret) | |  |  | TextField |
| `dns_he_user` | |  |  | TextField |
| `dns_he_password` (secret) | |  |  | TextField |
| `dns_he_ddns_key` (secret) | |  |  | TextField |
| `dns_infoblox_credentials` (secret) | |  |  | TextField |
| `dns_infoblox_server` | |  |  | TextField |
| `dns_inwx_user` | |  |  | TextField |
| `dns_inws_password` (secret) | |  |  | TextField |
| `dns_inwx_password` (secret) | |  |  | TextField |
| `dns_inwx_shared_secret` (secret) | |  |  | TextField |
| `dns_ionos_prefix` | |  |  | TextField |
| `dns_ionos_secret` (secret) | |  |  | TextField |
| `dns_ipv64_token` (secret) | |  |  | TextField |
| `dns_ispconfig_user` | |  |  | TextField |
| `dns_ispconfig_password` (secret) | |  |  | TextField |
| `dns_ispconfig_api` | |  |  | TextField |
| `dns_ispconfig_insecure` | | `1` |  | BooleanField |
| `dns_jd_id` | |  |  | TextField |
| `dns_jd_region` | |  |  | TextField |
| `dns_jd_secret` (secret) | |  |  | TextField |
| `dns_joker_username` | |  |  | TextField |
| `dns_joker_password` (secret) | |  |  | TextField |
| `dns_kinghost_username` | |  |  | TextField |
| `dns_kinghost_password` (secret) | |  |  | TextField |
| `dns_knot_server` | |  |  | TextField |
| `dns_knot_key` (secret) | |  |  | TextField |
| `dns_lexicon_provider` | | `cloudflare` | `aliyun`, `aurora`, `auto`, `azure`, `cloudflare`, `cloudns`, `cloudxns`, `conoha`, `constellix`, `digitalocean`, `dinahosting`, `directadmin`, `dnsimple`, `dnsmadeeasy`, `dnspark`, `dnspod`, `dreamhost`, `easydns`, `easyname`, `exoscale`, `gandi`, `gehirn`, `glesys`, `godaddy`, `googleclouddns`, `gratisdns`, `henet`, `hetzner`, `hover`, `infoblox`, `internetbs`, `inwx`, `linode`, `linode4`, `localzone`, `luadns`, `memset`, `namecheap`, `namesilo`, `netcup`, `nfsn`, `nsone`, `onapp`, `online`, `ovh`, `plesk`, `pointhq`, `powerdns`, `rackspace`, `rage4`, `route53`, `safedns`, `sakuracloud`, `softlayer`, `subreg`, `transip`, `vultr`, `yandex`, `zeit`, `zilore`, `zonomi` | OptionField |
| `dns_lexicon_user` | |  |  | TextField |
| `dns_lexicon_token` (secret) | |  |  | TextField |
| `dns_limacity_apikey` (secret) | |  |  | TextField |
| `dns_linode_key` (secret) | |  |  | TextField |
| `dns_linode_v4_key` (secret) | |  |  | TextField |
| `dns_loopia_api` | | `https://api.loopia.se/RPCSERV` |  | TextField |
| `dns_loopia_user` | |  |  | TextField |
| `dns_loopia_password` (secret) | |  |  | TextField |
| `dns_lua_email` | |  |  | TextField |
| `dns_lua_key` (secret) | |  |  | TextField |
| `dns_miab_user` | |  |  | TextField |
| `dns_miab_password` (secret) | |  |  | TextField |
| `dns_miab_server` | |  |  | TextField |
| `dns_me_key` (secret) | |  |  | TextField |
| `dns_me_secret` (secret) | |  |  | TextField |
| `dns_mydnsjp_masterid` | |  |  | TextField |
| `dns_mydnsjp_password` (secret) | |  |  | TextField |
| `dns_myloc_token` (secret) | |  |  | TextField |
| `dns_mythic_beasts_key` (secret) | |  |  | TextField |
| `dns_mythic_beasts_secret` (secret) | |  |  | TextField |
| `dns_namecheap_user` | |  |  | TextField |
| `dns_namecheap_api` (secret) | |  |  | TextField |
| `dns_namecheap_sourceip` | |  |  | TextField |
| `dns_namecom_user` | |  |  | TextField |
| `dns_namecom_token` (secret) | |  |  | TextField |
| `dns_namesilo_key` (secret) | |  |  | TextField |
| `dns_nederhost_key` (secret) | |  |  | TextField |
| `dns_netcup_cid` | |  |  | TextField |
| `dns_netcup_key` (secret) | |  |  | TextField |
| `dns_netcup_pw` (secret) | |  |  | TextField |
| `dns_njalla_token` (secret) | |  |  | TextField |
| `dns_nsone_key` (secret) | |  |  | TextField |
| `dns_nsupdate_server` | |  |  | TextField |
| `dns_nsupdate_zone` | |  |  | TextField |
| `dns_nsupdate_key` (secret) | |  |  | TextField |
| `dns_oci_cli_user` | |  |  | TextField |
| `dns_oci_cli_tenancy` | |  |  | TextField |
| `dns_oci_cli_region` | |  |  | TextField |
| `dns_oci_cli_key` (secret) | |  |  | TextField |
| `dns_online_key` (secret) | |  |  | TextField |
| `dns_openprovider_rest_username` | |  |  | TextField |
| `dns_openprovider_rest_password` (secret) | |  |  | TextField |
| `dns_opnsense_host` | | `localhost` |  | TextField |
| `dns_opnsense_port` | | `443` |  | TextField |
| `dns_opnsense_key` (secret) | |  |  | TextField |
| `dns_opnsense_token` (secret) | |  |  | TextField |
| `dns_opnsense_insecure` | | `0` |  | BooleanField |
| `dns_ovh_app_key` (secret) | |  |  | TextField |
| `dns_ovh_app_secret` (secret) | |  |  | TextField |
| `dns_ovh_consumer_key` (secret) | |  |  | TextField |
| `dns_ovh_endpoint` | |  |  | TextField |
| `dns_pleskxml_user` | |  |  | TextField |
| `dns_pleskxml_pass` (secret) | |  |  | TextField |
| `dns_pleskxml_uri` | |  |  | TextField |
| `dns_pdns_url` | |  |  | TextField |
| `dns_pdns_serverid` | |  |  | TextField |
| `dns_pdns_token` (secret) | |  |  | TextField |
| `dns_porkbun_key` (secret) | |  |  | TextField |
| `dns_porkbun_secret` (secret) | |  |  | TextField |
| `dns_sl_key` (secret) | |  |  | TextField |
| `dns_sl_apiver` | |  | `v1`, `v2` | OptionField |
| `dns_sl_token_lifetime` | |  |  | TextField |
| `dns_sl_account_id` | |  |  | TextField |
| `dns_sl_project_name` | |  |  | TextField |
| `dns_sl_login_name` | |  |  | TextField |
| `dns_sl_password` (secret) | |  |  | TextField |
| `dns_selfhost_apikey` (secret) | |  |  | TextField |
| `dns_selfhost_map` | |  |  | TextField |
| `dns_servercow_username` | |  |  | TextField |
| `dns_servercow_password` (secret) | |  |  | TextField |
| `dns_simply_api_key` (secret) | |  |  | TextField |
| `dns_simply_account_name` | |  |  | TextField |
| `dns_spaceship_api_key` (secret) | |  |  | TextField |
| `dns_spaceship_api_secret` (secret) | |  |  | TextField |
| `dns_spaceship_root_domain` | |  |  | TextField |
| `dns_technitium_token` (secret) | |  |  | TextField |
| `dns_technitium_hostname` | |  |  | TextField |
| `dns_transip_username` | |  |  | TextField |
| `dns_transip_key` (secret) | |  |  | TextField |
| `dns_transip_token_global_key` | | `0` |  | BooleanField |
| `dns_timeweb_token` (secret) | |  |  | TextField |
| `dns_udr_user` | |  |  | TextField |
| `dns_udr_password` (secret) | |  |  | TextField |
| `dns_uno_key` (secret) | |  |  | TextField |
| `dns_uno_user` | |  |  | TextField |
| `dns_vscale_key` (secret) | |  |  | TextField |
| `dns_vultr_key` (secret) | |  |  | TextField |
| `dns_yandex_token` (secret) | |  |  | TextField |
| `dns_zilore_key` (secret) | |  |  | TextField |
| `dns_zm_key` (secret) | |  |  | TextField |
| `dns_gdnsdk_user` | |  |  | TextField |
| `dns_gdnsdk_password` (secret) | |  |  | TextField |
| `dns_acmedns_user` | |  |  | TextField |
| `dns_acmedns_password` (secret) | |  |  | TextField |
| `dns_acmedns_subdomain` | |  |  | TextField |
| `dns_acmedns_updateurl` | |  |  | TextField |
| `dns_acmedns_baseurl` | |  |  | TextField |
| `dns_acmeproxy_endpoint` | |  |  | TextField |
| `dns_acmeproxy_username` | |  |  | TextField |
| `dns_acmeproxy_password` (secret) | |  |  | TextField |
| `dns_variomedia_key` (secret) | |  |  | TextField |
| `dns_schlundtech_user` | |  |  | TextField |
| `dns_schlundtech_password` (secret) | |  |  | TextField |
| `dns_easydns_apitoken` (secret) | |  |  | TextField |
| `dns_easydns_apikey` (secret) | |  |  | TextField |
| `dns_edgecenter_apikey` (secret) | |  |  | TextField |
| `dns_euserv_user` | |  |  | TextField |
| `dns_euserv_password` (secret) | |  |  | TextField |
| `dns_leaseweb_key` (secret) | |  |  | TextField |
| `dns_cn_user` | |  |  | TextField |
| `dns_cn_password` (secret) | |  |  | TextField |
| `dns_arvan_token` (secret) | |  |  | TextField |
| `dns_artfiles_username` | |  |  | TextField |
| `dns_artfiles_password` (secret) | |  |  | TextField |
| `dns_hetzner_token` (secret) | |  |  | TextField |
| `dns_hetznercloud_token` (secret) | |  |  | TextField |
| `dns_hexonet_login` | |  |  | TextField |
| `dns_hexonet_password` (secret) | |  |  | TextField |
| `dns_1984hosting_user` | |  |  | TextField |
| `dns_1984hosting_password` (secret) | |  |  | TextField |
| `dns_1984hosting_totp_secret` (secret) | |  |  | TextField |
| `dns_kas_login` | |  |  | TextField |
| `dns_kas_authdata` (secret) | |  |  | TextField |
| `dns_kas_authtype` | | `plain` | `plain`, `sha1` | OptionField |
| `dns_dnsmint_api_key` (secret) | |  |  | TextField |
| `dns_desec_token` (secret) | |  |  | TextField |
| `dns_desec_name` | |  |  | TextField |
| `dns_infomaniak_token` (secret) | |  |  | TextField |
| `dns_zone_username` | |  |  | TextField |
| `dns_zone_key` (secret) | |  |  | TextField |
| `dns_dynv6_token` (secret) | |  |  | TextField |
| `dns_cpanel_user` | |  |  | TextField |
| `dns_cpanel_token` (secret) | |  |  | TextField |
| `dns_cpanel_hostname` | |  |  | TextField |
| `dns_regru_username` | |  |  | TextField |
| `dns_regru_password` (secret) | |  |  | TextField |
| `dns_nic_username` | |  |  | TextField |
| `dns_nic_password` (secret) | |  |  | TextField |
| `dns_nic_client` | |  |  | TextField |
| `dns_nic_secret` (secret) | |  |  | TextField |
| `dns_websupport_api_key` (secret) | |  |  | TextField |
| `dns_websupport_api_secret` (secret) | |  |  | TextField |
| `dns_wedos_username` | |  |  | TextField |
| `dns_wedos_wapipass` (secret) | |  |  | TextField |
| `dns_world4you_username` | |  |  | TextField |
| `dns_world4you_password` (secret) | |  |  | TextField |
| `dns_aurora_key` (secret) | |  |  | TextField |
| `dns_aurora_secret` (secret) | |  |  | TextField |
| `dns_conoha_user` | |  |  | TextField |
| `dns_conoha_password` (secret) | |  |  | TextField |
| `dns_conoha_tenantid` | |  |  | TextField |
| `dns_conoha_idapi` | | `https://identity.xxxx.conoha.io/v2.0` |  | TextField |
| `dns_constellix_key` (secret) | |  |  | TextField |
| `dns_constellix_secret` (secret) | |  |  | TextField |
| `dns_exoscale_key` (secret) | |  |  | TextField |
| `dns_exoscale_secret` (secret) | |  |  | TextField |
| `dns_internetbs_key` (secret) | |  |  | TextField |
| `dns_internetbs_password` (secret) | |  |  | TextField |
| `dns_pointhq_key` (secret) | |  |  | TextField |
| `dns_pointhq_email` | |  |  | TextField |
| `dns_rackspace_user` | |  |  | TextField |
| `dns_rackspace_key` (secret) | |  |  | TextField |
| `dns_rage4_token` (secret) | |  |  | TextField |
| `dns_rage4_user` | |  |  | TextField |
| `dns_rcode0_api_token` (secret) | |  |  | TextField |
| `dns_rcode0_url` | | `https://my.rcodezero.at` |  | TextField |
| `dns_rcode0_ttl` | | `60` |  | IntegerField |
| `dns_mijnhost_api_key` (secret) | |  |  | TextField |
| `dns_scaleway_token` (secret) | |  |  | TextField |
| `dns_zoneedit_id` | |  |  | TextField |
| `dns_zoneedit_token` (secret) | |  |  | TextField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `acmeclient/validations` | the API controller |
| `key` | `validation` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `update`, del: `del` | the API action names |
| `secret_fields` | the 157 fields marked "(secret)" above | fields the module hides in its output |
| `apply` | `acmeclient/service/reconfigure` | the API call that applies the change. The module calls it once, and only after it changed something |
