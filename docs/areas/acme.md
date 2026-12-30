<!-- Generated from meta/areas.yml by make docs; do not edit. -->
# Area `acme`

## ACME account

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `acmeclient/accounts` |
| Key | `account` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: update` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | `acmeclient/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | `key`, `eab_hmac` |
| Separators | - |
| Privileges | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) |
| Minimum OPNsense | - |
| Plugin | `os-acme-client` |
| Stage | v0 |

Adding an account does not register it with the CA. `acmeclient/accounts/register/<uuid>` does that. Never send `key`, `statusCode` or `statusLastUpdate`. The API returns the account private key `key` and the EAB values. The module finds an account by its name, so keep names unique.

### Fields

Read from `accounts.account` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml) of `opnsense/plugins`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `id` | UniqueIdField |  |  |  |
| `enabled` | BooleanField | yes | `1` |  |
| `name` | TextField | yes |  |  |
| `description` | TextField |  |  |  |
| `email` | EmailField |  |  |  |
| `ca` | OptionField | yes | `letsencrypt` | `buypass`, `buypass_test`, `google`, `google_test`, `letsencrypt`, `letsencrypt_test`, `sslcom`, `zerossl`, `custom` |
| `custom_ca` | TextField |  |  |  |
| `eab_kid` | TextField |  |  |  |
| `eab_hmac` (secret) | TextField |  |  |  |
| `key` (secret) | TextField |  |  |  |
| `statusCode` | IntegerField |  | `100` |  |
| `statusLastUpdate` | IntegerField |  |  |  |

### Examples

```yaml
- name: Add a Let's Encrypt staging account
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/accounts"
    key: "account"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    secret_fields: ["key", "eab_hmac"]
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "routerops example"
          ca: "letsencrypt_test"
          email: "acme@routerops.test"

- name: Remove an account
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/accounts"
    key: "account"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    secret_fields: ["key", "eab_hmac"]
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "routerops example"
        state: "absent"
```

## ACME certificate

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `acmeclient/certificates` |
| Key | `certificate` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: update` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | `acmeclient/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | - |
| Separators | - |
| Privileges | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) |
| Minimum OPNsense | - |
| Plugin | `os-acme-client` |
| Stage | v0 |

Adding a certificate does not issue it. `acmeclient/certificates/sign/<uuid>` issues it, and so does the renewal job (ACME enabled with auto renewal). Both contact the CA. `account` and `validationMethod` take the uuid of an enabled account and an enabled validation. Never send `certRefId`, `lastUpdate`, `statusCode` or `statusLastUpdate`. Deleting a certificate runs `acme.sh --remove` first and takes a few seconds. OPNsense deletes an account even while a certificate uses it, and the certificate's `account` is then empty. The module finds a certificate by its name, so keep names unique. In the examples, replace `EXAMPLE_ACCOUNT_UUID` and `EXAMPLE_VALIDATION_UUID` with the `uuid` values that the account and validation examples return.

### Fields

Read from `certificates.certificate` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml) of `opnsense/plugins`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `id` | UniqueIdField |  |  |  |
| `enabled` | BooleanField | yes | `1` |  |
| `name` | TextField | yes |  |  |
| `description` | TextField |  |  |  |
| `altNames` | CSVListField, multiple |  |  |  |
| `account` | ModelRelationField | yes |  |  |
| `validationMethod` | ModelRelationField | yes |  |  |
| `keyLength` | OptionField | yes | `key_4096` | `key_2048`, `key_3072`, `key_4096`, `key_ec256`, `key_ec384` |
| `ocsp` | BooleanField |  | `0` |  |
| `profile` | TextField |  |  |  |
| `restartActions` | ModelRelationField, multiple |  |  |  |
| `autoRenewal` | BooleanField | yes | `1` |  |
| `renewInterval` | IntegerField | yes | `60` |  |
| `aliasmode` | OptionField | yes | `none` | `none`, `automatic`, `domain`, `challenge` |
| `domainalias` | TextField |  |  |  |
| `challengealias` | TextField |  |  |  |
| `certRefId` | TextField |  |  |  |
| `lastUpdate` | IntegerField |  |  |  |
| `statusCode` | IntegerField |  | `100` |  |
| `statusLastUpdate` | IntegerField |  |  |  |

### Examples

```yaml
- name: Add a certificate
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/certificates"
    key: "certificate"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "rt-example.routerops.test"
          altNames: ["www.rt-example.routerops.test"]
          account: "EXAMPLE_ACCOUNT_UUID"
          validationMethod: "EXAMPLE_VALIDATION_UUID"
          description: "routerops example"

- name: Remove a certificate
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/certificates"
    key: "certificate"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "rt-example.routerops.test"
        state: "absent"
```

## ACME validation

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `acmeclient/validations` |
| Key | `validation` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: update` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | `acmeclient/service/reconfigure` |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | - |
| Secret fields | `dns_cf_token`, `dns_cf_key` |
| Separators | - |
| Privileges | `page-services-acmeclient` ("Services: ACME Client", `api/acmeclient/*`) |
| Minimum OPNsense | - |
| Plugin | `os-acme-client` |
| Stage | v0 |

OPNsense calls this a challenge type. The API returns DNS provider credentials as plain fields. List the ones your provider uses in `secret_fields`, as the example does for Cloudflare. The module finds a validation by its name, so keep names unique.

### Fields

Read from `validations.validation` in [`AcmeClient.xml`](https://github.com/opnsense/plugins/blob/26.7.11/security/acme-client/src/opnsense/mvc/app/models/OPNsense/AcmeClient/AcmeClient.xml) of `opnsense/plugins`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `id` | UniqueIdField |  |  |  |
| `enabled` | BooleanField | yes | `1` |  |
| `name` | TextField | yes |  |  |
| `description` | TextField |  |  |  |
| `method` | OptionField | yes | `dns01` | `http01`, `dns01`, `tlsalpn01` |
| `http_service` | OptionField | yes | `opnsense` | `opnsense`, `haproxy` |
| `http_opn_autodiscovery` | BooleanField |  | `1` |  |
| `http_opn_interface` | InterfaceField |  |  |  |
| `http_opn_ipaddresses` | CSVListField, multiple |  |  |  |
| `http_haproxyInject` | BooleanField |  | `1` |  |
| `http_haproxyFrontends` | ModelRelationField, multiple |  |  |  |
| `tlsalpn_service` | OptionField | yes | `acme` | `acme` |
| `tlsalpn_acme_autodiscovery` | BooleanField |  | `1` |  |
| `tlsalpn_acme_interface` | InterfaceField |  |  |  |
| `tlsalpn_acme_ipaddresses` | CSVListField, multiple |  |  |  |
| `dns_service` | OptionField | yes | `dns_freedns` | `dns_1984hosting`, `dns_acmedns`, `dns_acmeproxy`, `dns_active24`, `dns_ad`, `dns_ali`, `dns_kas`, `dns_arvan`, `dns_artfiles`, `dns_aurora`, `dns_autodns`, `dns_aws`, `dns_azure`, `dns_bhosted`, `dns_bunny`, `dns_cloudns`, `dns_cf`, `dns_cx`, `dns_cn`, `dns_conoha`, `dns_constellix`, `dns_cpanel`, `dns_cyon`, `dns_ddnss`, `dns_desec`, `dns_dgon`, `dns_da`, `dns_dnsexit`, `dns_dnshome`, `dns_dnsimple`, `dns_dnsmint`, `dns_dnsservices`, `dns_domeneshop`, `dns_me`, `dns_dp`, `dns_doapi`, `dns_do`, `dns_dreamhost`, `dns_duckdns`, `dns_dyn`, `dns_dynu`, `dns_dynv6`, `dns_easydns`, `dns_edgecenter`, `dns_euserv`, `dns_exoscale`, `dns_fornex`, `dns_freedns`, `dns_freemyip`, `dns_gandi_livedns`, `dns_gcore`, `dns_gd`, `dns_gcloud`, `dns_googledomains`, `dns_gdnsdk`, `dns_hetzner`, `dns_hetznercloud`, `dns_hexonet`, `dns_hostingde`, `dns_hostinger`, `dns_he`, `dns_he_ddns`, `dns_infoblox`, `dns_infomaniak`, `dns_internetbs`, `dns_inwx`, `dns_ionos`, `dns_ipv64`, `dns_ispconfig`, `dns_jd`, `dns_joker`, `dns_kinghost`, `dns_knot`, `dns_leaseweb`, `dns_lexicon`, `dns_limacity`, `dns_linode`, `dns_linode_v4`, `dns_loopia`, `dns_lua`, `dns_miab`, `dns_mijnhost`, `dns_mydnsjp`, `dns_myloc`, `dns_mythic_beasts`, `dns_namecom`, `dns_namecheap`, `dns_namesilo`, `dns_nederhost`, `dns_netcup`, `dns_nic`, `dns_njalla`, `dns_nsone`, `dns_nsupdate`, `dns_online`, `dns_openprovider_rest`, `dns_opnsense`, `dns_oci`, `dns_ovh`, `dns_pdns`, `dns_pleskxml`, `dns_pointhq`, `dns_porkbun`, `dns_rackspace`, `dns_rage4`, `dns_rcode0`, `dns_regru`, `dns_scaleway`, `dns_schlundtech`, `dns_selectel`, `dns_selfhost`, `dns_servercow`, `dns_simply`, `dns_spaceship`, `dns_technitium`, `dns_timeweb`, `dns_transip`, `dns_udr`, `dns_unoeuro`, `dns_variomedia`, `dns_vscale`, `dns_vultr`, `dns_websupport`, `dns_wedos`, `dns_world4you`, `dns_yandex`, `dns_zilore`, `dns_zone`, `dns_zoneedit`, `dns_zonomi` |
| `dns_sleep` | IntegerField | yes | `0` |  |
| `dns_active24_api_key` | TextField |  |  |  |
| `dns_active24_api_secret` | TextField |  |  |  |
| `dns_ad_key` | TextField |  |  |  |
| `dns_ali_key` | TextField |  |  |  |
| `dns_ali_secret` | TextField |  |  |  |
| `dns_autodns_user` | TextField |  |  |  |
| `dns_autodns_password` | TextField |  |  |  |
| `dns_autodns_context` | TextField |  |  |  |
| `dns_aws_id` | TextField |  |  |  |
| `dns_aws_secret` | TextField |  |  |  |
| `dns_azuredns_subscriptionid` | TextField |  |  |  |
| `dns_azuredns_tenantid` | TextField |  |  |  |
| `dns_azuredns_appid` | TextField |  |  |  |
| `dns_azuredns_clientsecret` | TextField |  |  |  |
| `dns_azuredns_managedidentity` | BooleanField |  | `0` |  |
| `dns_bhosted_user` | TextField |  |  |  |
| `dns_bhosted_password` | TextField |  |  |  |
| `dns_bhosted_ttl` | TextField |  |  |  |
| `dns_bhosted_sld` | TextField |  |  |  |
| `dns_bhosted_tld` | TextField |  |  |  |
| `dns_bunny_api_key` | TextField |  |  |  |
| `dns_cf_email` | TextField |  |  |  |
| `dns_cf_key` (secret) | TextField |  |  |  |
| `dns_cf_token` (secret) | TextField |  |  |  |
| `dns_cf_account_id` | TextField |  |  |  |
| `dns_cf_zone_id` | TextField |  |  |  |
| `dns_cloudns_auth_id` | TextField |  |  |  |
| `dns_cloudns_sub_auth_id` | TextField |  |  |  |
| `dns_cloudns_auth_password` | TextField |  |  |  |
| `dns_cx_key` | TextField |  |  |  |
| `dns_cx_secret` | TextField |  |  |  |
| `dns_cyon_user` | TextField |  |  |  |
| `dns_cyon_password` | TextField |  |  |  |
| `dns_da_key` | TextField |  |  |  |
| `dns_da_insecure` | BooleanField |  | `1` |  |
| `dns_ddnss_token` | TextField |  |  |  |
| `dns_dgon_key` | TextField |  |  |  |
| `dns_dnsexit_auth_user` | TextField |  |  |  |
| `dns_dnsexit_auth_pass` | TextField |  |  |  |
| `dns_dnsexit_api` | TextField |  |  |  |
| `dns_dnshome_password` | TextField |  |  |  |
| `dns_dnshome_subdomain` | TextField |  |  |  |
| `dns_dnsimple_token` | TextField |  |  |  |
| `dns_dnsservices_user` | TextField |  |  |  |
| `dns_dnsservices_password` | TextField |  |  |  |
| `dns_doapi_token` | TextField |  |  |  |
| `dns_do_pid` | TextField |  |  |  |
| `dns_do_password` | TextField |  |  |  |
| `dns_domeneshop_token` | TextField |  |  |  |
| `dns_domeneshop_secret` | TextField |  |  |  |
| `dns_dp_id` | TextField |  |  |  |
| `dns_dp_key` | TextField |  |  |  |
| `dns_dh_key` | TextField |  |  |  |
| `dns_duckdns_token` | TextField |  |  |  |
| `dns_dyn_customer` | TextField |  |  |  |
| `dns_dyn_user` | TextField |  |  |  |
| `dns_dyn_password` | TextField |  |  |  |
| `dns_dynu_clientid` | TextField |  |  |  |
| `dns_dynu_secret` | TextField |  |  |  |
| `dns_freedns_user` | TextField |  |  |  |
| `dns_freedns_password` | TextField |  |  |  |
| `dns_freemyip_token` | TextField |  |  |  |
| `dns_fornex_api_key` | TextField |  |  |  |
| `dns_gandi_livedns_key` | TextField |  |  |  |
| `dns_gandi_livedns_token` | TextField |  |  |  |
| `dns_gcloud_key` | TextField |  |  |  |
| `dns_gcore_token` | TextField |  |  |  |
| `dns_googledomains_access_token` | TextField |  |  |  |
| `dns_googledomains_zone` | TextField |  |  |  |
| `dns_gd_key` | TextField |  |  |  |
| `dns_gd_secret` | TextField |  |  |  |
| `dns_hostingde_server` | TextField |  |  |  |
| `dns_hostingde_apiKey` | TextField |  |  |  |
| `dns_hostinger_token` | TextField |  |  |  |
| `dns_he_user` | TextField |  |  |  |
| `dns_he_password` | TextField |  |  |  |
| `dns_he_ddns_key` | TextField |  |  |  |
| `dns_infoblox_credentials` | TextField |  |  |  |
| `dns_infoblox_server` | TextField |  |  |  |
| `dns_inwx_user` | TextField |  |  |  |
| `dns_inws_password` | TextField |  |  |  |
| `dns_inwx_password` | TextField |  |  |  |
| `dns_inwx_shared_secret` | TextField |  |  |  |
| `dns_ionos_prefix` | TextField |  |  |  |
| `dns_ionos_secret` | TextField |  |  |  |
| `dns_ipv64_token` | TextField |  |  |  |
| `dns_ispconfig_user` | TextField |  |  |  |
| `dns_ispconfig_password` | TextField |  |  |  |
| `dns_ispconfig_api` | TextField |  |  |  |
| `dns_ispconfig_insecure` | BooleanField |  | `1` |  |
| `dns_jd_id` | TextField |  |  |  |
| `dns_jd_region` | TextField |  |  |  |
| `dns_jd_secret` | TextField |  |  |  |
| `dns_joker_username` | TextField |  |  |  |
| `dns_joker_password` | TextField |  |  |  |
| `dns_kinghost_username` | TextField |  |  |  |
| `dns_kinghost_password` | TextField |  |  |  |
| `dns_knot_server` | TextField |  |  |  |
| `dns_knot_key` | TextField |  |  |  |
| `dns_lexicon_provider` | OptionField |  | `cloudflare` | `aliyun`, `aurora`, `auto`, `azure`, `cloudflare`, `cloudns`, `cloudxns`, `conoha`, `constellix`, `digitalocean`, `dinahosting`, `directadmin`, `dnsimple`, `dnsmadeeasy`, `dnspark`, `dnspod`, `dreamhost`, `easydns`, `easyname`, `exoscale`, `gandi`, `gehirn`, `glesys`, `godaddy`, `googleclouddns`, `gratisdns`, `henet`, `hetzner`, `hover`, `infoblox`, `internetbs`, `inwx`, `linode`, `linode4`, `localzone`, `luadns`, `memset`, `namecheap`, `namesilo`, `netcup`, `nfsn`, `nsone`, `onapp`, `online`, `ovh`, `plesk`, `pointhq`, `powerdns`, `rackspace`, `rage4`, `route53`, `safedns`, `sakuracloud`, `softlayer`, `subreg`, `transip`, `vultr`, `yandex`, `zeit`, `zilore`, `zonomi` |
| `dns_lexicon_user` | TextField |  |  |  |
| `dns_lexicon_token` | TextField |  |  |  |
| `dns_limacity_apikey` | TextField |  |  |  |
| `dns_linode_key` | TextField |  |  |  |
| `dns_linode_v4_key` | TextField |  |  |  |
| `dns_loopia_api` | TextField |  | `https://api.loopia.se/RPCSERV` |  |
| `dns_loopia_user` | TextField |  |  |  |
| `dns_loopia_password` | TextField |  |  |  |
| `dns_lua_email` | TextField |  |  |  |
| `dns_lua_key` | TextField |  |  |  |
| `dns_miab_user` | TextField |  |  |  |
| `dns_miab_password` | TextField |  |  |  |
| `dns_miab_server` | TextField |  |  |  |
| `dns_me_key` | TextField |  |  |  |
| `dns_me_secret` | TextField |  |  |  |
| `dns_mydnsjp_masterid` | TextField |  |  |  |
| `dns_mydnsjp_password` | TextField |  |  |  |
| `dns_myloc_token` | TextField |  |  |  |
| `dns_mythic_beasts_key` | TextField |  |  |  |
| `dns_mythic_beasts_secret` | TextField |  |  |  |
| `dns_namecheap_user` | TextField |  |  |  |
| `dns_namecheap_api` | TextField |  |  |  |
| `dns_namecheap_sourceip` | TextField |  |  |  |
| `dns_namecom_user` | TextField |  |  |  |
| `dns_namecom_token` | TextField |  |  |  |
| `dns_namesilo_key` | TextField |  |  |  |
| `dns_nederhost_key` | TextField |  |  |  |
| `dns_netcup_cid` | TextField |  |  |  |
| `dns_netcup_key` | TextField |  |  |  |
| `dns_netcup_pw` | TextField |  |  |  |
| `dns_njalla_token` | TextField |  |  |  |
| `dns_nsone_key` | TextField |  |  |  |
| `dns_nsupdate_server` | TextField |  |  |  |
| `dns_nsupdate_zone` | TextField |  |  |  |
| `dns_nsupdate_key` | TextField |  |  |  |
| `dns_oci_cli_user` | TextField |  |  |  |
| `dns_oci_cli_tenancy` | TextField |  |  |  |
| `dns_oci_cli_region` | TextField |  |  |  |
| `dns_oci_cli_key` | TextField |  |  |  |
| `dns_online_key` | TextField |  |  |  |
| `dns_openprovider_rest_username` | TextField |  |  |  |
| `dns_openprovider_rest_password` | TextField |  |  |  |
| `dns_opnsense_host` | TextField |  | `localhost` |  |
| `dns_opnsense_port` | TextField |  | `443` |  |
| `dns_opnsense_key` | TextField |  |  |  |
| `dns_opnsense_token` | TextField |  |  |  |
| `dns_opnsense_insecure` | BooleanField |  | `0` |  |
| `dns_ovh_app_key` | TextField |  |  |  |
| `dns_ovh_app_secret` | TextField |  |  |  |
| `dns_ovh_consumer_key` | TextField |  |  |  |
| `dns_ovh_endpoint` | TextField |  |  |  |
| `dns_pleskxml_user` | TextField |  |  |  |
| `dns_pleskxml_pass` | TextField |  |  |  |
| `dns_pleskxml_uri` | TextField |  |  |  |
| `dns_pdns_url` | TextField |  |  |  |
| `dns_pdns_serverid` | TextField |  |  |  |
| `dns_pdns_token` | TextField |  |  |  |
| `dns_porkbun_key` | TextField |  |  |  |
| `dns_porkbun_secret` | TextField |  |  |  |
| `dns_sl_key` | TextField |  |  |  |
| `dns_sl_apiver` | OptionField |  |  | `v1`, `v2` |
| `dns_sl_token_lifetime` | TextField |  |  |  |
| `dns_sl_account_id` | TextField |  |  |  |
| `dns_sl_project_name` | TextField |  |  |  |
| `dns_sl_login_name` | TextField |  |  |  |
| `dns_sl_password` | TextField |  |  |  |
| `dns_selfhost_apikey` | TextField |  |  |  |
| `dns_selfhost_map` | TextField |  |  |  |
| `dns_servercow_username` | TextField |  |  |  |
| `dns_servercow_password` | TextField |  |  |  |
| `dns_simply_api_key` | TextField |  |  |  |
| `dns_simply_account_name` | TextField |  |  |  |
| `dns_spaceship_api_key` | TextField |  |  |  |
| `dns_spaceship_api_secret` | TextField |  |  |  |
| `dns_spaceship_root_domain` | TextField |  |  |  |
| `dns_technitium_token` | TextField |  |  |  |
| `dns_technitium_hostname` | TextField |  |  |  |
| `dns_transip_username` | TextField |  |  |  |
| `dns_transip_key` | TextField |  |  |  |
| `dns_transip_token_global_key` | BooleanField |  | `0` |  |
| `dns_timeweb_token` | TextField |  |  |  |
| `dns_udr_user` | TextField |  |  |  |
| `dns_udr_password` | TextField |  |  |  |
| `dns_uno_key` | TextField |  |  |  |
| `dns_uno_user` | TextField |  |  |  |
| `dns_vscale_key` | TextField |  |  |  |
| `dns_vultr_key` | TextField |  |  |  |
| `dns_yandex_token` | TextField |  |  |  |
| `dns_zilore_key` | TextField |  |  |  |
| `dns_zm_key` | TextField |  |  |  |
| `dns_gdnsdk_user` | TextField |  |  |  |
| `dns_gdnsdk_password` | TextField |  |  |  |
| `dns_acmedns_user` | TextField |  |  |  |
| `dns_acmedns_password` | TextField |  |  |  |
| `dns_acmedns_subdomain` | TextField |  |  |  |
| `dns_acmedns_updateurl` | TextField |  |  |  |
| `dns_acmedns_baseurl` | TextField |  |  |  |
| `dns_acmeproxy_endpoint` | TextField |  |  |  |
| `dns_acmeproxy_username` | TextField |  |  |  |
| `dns_acmeproxy_password` | TextField |  |  |  |
| `dns_variomedia_key` | TextField |  |  |  |
| `dns_schlundtech_user` | TextField |  |  |  |
| `dns_schlundtech_password` | TextField |  |  |  |
| `dns_easydns_apitoken` | TextField |  |  |  |
| `dns_easydns_apikey` | TextField |  |  |  |
| `dns_edgecenter_apikey` | TextField |  |  |  |
| `dns_euserv_user` | TextField |  |  |  |
| `dns_euserv_password` | TextField |  |  |  |
| `dns_leaseweb_key` | TextField |  |  |  |
| `dns_cn_user` | TextField |  |  |  |
| `dns_cn_password` | TextField |  |  |  |
| `dns_arvan_token` | TextField |  |  |  |
| `dns_artfiles_username` | TextField |  |  |  |
| `dns_artfiles_password` | TextField |  |  |  |
| `dns_hetzner_token` | TextField |  |  |  |
| `dns_hetznercloud_token` | TextField |  |  |  |
| `dns_hexonet_login` | TextField |  |  |  |
| `dns_hexonet_password` | TextField |  |  |  |
| `dns_1984hosting_user` | TextField |  |  |  |
| `dns_1984hosting_password` | TextField |  |  |  |
| `dns_1984hosting_totp_secret` | TextField |  |  |  |
| `dns_kas_login` | TextField |  |  |  |
| `dns_kas_authdata` | TextField |  |  |  |
| `dns_kas_authtype` | OptionField |  | `plain` | `plain`, `sha1` |
| `dns_dnsmint_api_key` | TextField |  |  |  |
| `dns_desec_token` | TextField |  |  |  |
| `dns_desec_name` | TextField |  |  |  |
| `dns_infomaniak_token` | TextField |  |  |  |
| `dns_zone_username` | TextField |  |  |  |
| `dns_zone_key` | TextField |  |  |  |
| `dns_dynv6_token` | TextField |  |  |  |
| `dns_cpanel_user` | TextField |  |  |  |
| `dns_cpanel_token` | TextField |  |  |  |
| `dns_cpanel_hostname` | TextField |  |  |  |
| `dns_regru_username` | TextField |  |  |  |
| `dns_regru_password` | TextField |  |  |  |
| `dns_nic_username` | TextField |  |  |  |
| `dns_nic_password` | TextField |  |  |  |
| `dns_nic_client` | TextField |  |  |  |
| `dns_nic_secret` | TextField |  |  |  |
| `dns_websupport_api_key` | TextField |  |  |  |
| `dns_websupport_api_secret` | TextField |  |  |  |
| `dns_wedos_username` | TextField |  |  |  |
| `dns_wedos_wapipass` | TextField |  |  |  |
| `dns_world4you_username` | TextField |  |  |  |
| `dns_world4you_password` | TextField |  |  |  |
| `dns_aurora_key` | TextField |  |  |  |
| `dns_aurora_secret` | TextField |  |  |  |
| `dns_conoha_user` | TextField |  |  |  |
| `dns_conoha_password` | TextField |  |  |  |
| `dns_conoha_tenantid` | TextField |  |  |  |
| `dns_conoha_idapi` | TextField |  | `https://identity.xxxx.conoha.io/v2.0` |  |
| `dns_constellix_key` | TextField |  |  |  |
| `dns_constellix_secret` | TextField |  |  |  |
| `dns_exoscale_key` | TextField |  |  |  |
| `dns_exoscale_secret` | TextField |  |  |  |
| `dns_internetbs_key` | TextField |  |  |  |
| `dns_internetbs_password` | TextField |  |  |  |
| `dns_pointhq_key` | TextField |  |  |  |
| `dns_pointhq_email` | TextField |  |  |  |
| `dns_rackspace_user` | TextField |  |  |  |
| `dns_rackspace_key` | TextField |  |  |  |
| `dns_rage4_token` | TextField |  |  |  |
| `dns_rage4_user` | TextField |  |  |  |
| `dns_rcode0_api_token` | TextField |  |  |  |
| `dns_rcode0_url` | TextField |  | `https://my.rcodezero.at` |  |
| `dns_rcode0_ttl` | IntegerField |  | `60` |  |
| `dns_mijnhost_api_key` | TextField |  |  |  |
| `dns_scaleway_token` | TextField |  |  |  |
| `dns_zoneedit_id` | TextField |  |  |  |
| `dns_zoneedit_token` | TextField |  |  |  |

### Examples

```yaml
- name: Validate through Cloudflare DNS
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/validations"
    key: "validation"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    secret_fields: ["dns_cf_token", "dns_cf_key"]
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "routerops example"
          method: "dns01"
          dns_service: "dns_cf"
          dns_cf_token: "EXAMPLE_TOKEN"

- name: Remove a validation
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "acmeclient/validations"
    key: "validation"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "update"
    secret_fields: ["dns_cf_token", "dns_cf_key"]
    apply: "acmeclient/service/reconfigure"
    items:
      - fields:
          name: "routerops example"
        state: "absent"
```
