# Usage

How to connect, which module to use, and what to do when a task fails. The presets and fields for each part of OPNsense are on the [area pages](areas/README.md). `ansible-doc routerops.opnsense.item` and `ansible-doc routerops.opnsense.settings` explain every option.

## Create an API key

1. In OPNsense, open System -> Access -> Users and add an API user for Ansible. Don't use the key of `root`.
2. Give the API user the privileges the area pages name, and no others.
3. In the row of the API user, click "Generate and download API key". OPNsense shows the secret only in this file.
4. Store the key and the secret in Ansible Vault or your password manager.

## Connect

The modules call the API from the host the task runs on, so run them on `localhost`:

```yaml
- name: Manage the firewall
  hosts: localhost
  gather_facts: false
  module_defaults:
    group/routerops.opnsense.opnsense:
      url: https://fw.example
      api_key: "{{ opnsense_api_key }}"
      api_secret: "{{ opnsense_api_secret }}"
  tasks:
    - name: Enable TXT records for host overrides
      routerops.opnsense.settings:
        preset: unbound_general
        fields:
          txtsupport: true
```

The connection then applies to every task of the play. Instead of the three options you can set the environment variables `OPNSENSE_URL`, `OPNSENSE_API_KEY` and `OPNSENSE_API_SECRET`.

If OPNsense uses a self-signed certificate, install its CA on the host the task runs on. `validate_certs: false` turns the check off and is only for test systems.

## Start with the example playbook

[configure-firewall.yml](examples/configure-firewall.yml) adds an alias, a firewall rule, a DNS name and a DHCP reservation. If you run it unchanged, it adds these examples to your firewall.

1. Copy the file into your project.
2. Replace the names, the IP addresses and the MAC address with your own. Delete the tasks you do not need.
3. Set the environment variables from [Connect](#connect).
4. See what would change: `ansible-playbook configure-firewall.yml --check --diff`
5. Run it: `ansible-playbook configure-firewall.yml`

The DNS name needs Unbound, and the DHCP reservation needs Dnsmasq as the DHCP server.

## Which module to use

Each section of an area page names its module. The difference is how often a thing can exist:

| | `item` | `settings` |
|---|---|---|
| Manages | things you can have many of: firewall aliases, cron jobs, users | one page of settings that always exists: Unbound general, node_exporter |
| Your values go under | `items`, a list. Each item has its own `fields` | `fields` |
| Can it add and delete? | yes, with `state: present` (the default) and `state: absent` | no, it only changes values |
| How it finds the right one | by the `lookup` fields, for example the name of an alias | no search needed, there is only one |
| Fields you leave out | get the OPNsense default in a new item and keep their value in an existing one | keep their value |
| Only here | `state: query` looks an item up without changing it, `purge` deletes every item you did not list | - |

Both modules compare your fields with the values in OPNsense and write only if a field differs. If `apply` is set, they apply once, after all writes. With `force_apply: true`, they apply even if nothing was written. In check mode, changed means that the task would write.

Before you use `purge`, read "Good to know" on the area page and run the task with `--check`. Some areas list items that OPNsense created itself.

Some parts of OPNsense need both modules. Dnsmasq, for example, has its general settings (`settings`) and its hosts, ranges and options (`item`). They are on the same area page.

## Presets

A preset holds everything the module has to know about the API of one item type or settings page: the path, the action names, how to find an existing item, and which fields are secret. You name the preset and pass your values:

```yaml
- name: Send a domain to another server
  routerops.opnsense.item:
    preset: dnsmasq_domain_override
    items:
      - fields:
          domain: example.test
          ip: 10.0.0.53
          ipset: ""
```

The [area pages](areas/README.md) list all presets, with their fields and examples. Each preset belongs to one module, `item` or `settings`.

A preset does not limit the fields. The module passes every field you name to OPNsense, and OPNsense decides whether the field and its value are valid.

## Manage several items in one task

`items` is a list, and each `- fields:` in it is one item. This task keeps two host overrides and removes a third:

```yaml
- name: Keep the DNS overrides
  routerops.opnsense.item:
    preset: unbound_host_override
    items:
      - fields:
          hostname: nas
          domain: example.test
          rr: A
          server: 192.0.2.10
      - fields:
          hostname: printer
          domain: example.test
          rr: A
          server: 192.0.2.11
      - fields:
          hostname: old-server
          domain: example.test
          rr: A
        state: absent
```

The keys under `fields` are the names OPNsense uses. `state` and `write_only` belong to the module, so they go next to `fields`. Each item can set its own.

One task with several items is faster than a loop over single items, because the module searches and applies only once. Two items in a task must not have the same `lookup` values.

## Override a part of a preset

To change one part of a preset, set that option in the task. Everything else still comes from the preset. This example assumes that OPNsense has renamed one action:

```yaml
- name: Send a domain to another server
  routerops.opnsense.item:
    preset: dnsmasq_domain_override
    actions:
      set: setDomainOverride
    items:
      - fields:
          domain: example.test
          ip: 10.0.0.53
          ipset: ""
```

To see what a preset sets, look at the end of its section on the area page.

| Option | What your value does |
|---|---|
| `actions`, `separators` | is merged into the preset. Only the names you list change |
| `path`, `key`, `apply`, `id_format` | replaces the value of the preset. `apply: ""` saves without applying |
| `lookup`, `always_send`, `ordered_fields` | replaces the whole list, so include the entries you want to keep |
| `secret_fields` | is added to the list of the preset. You cannot remove a field from it |

Be careful with `lookup`, because it decides which existing item a task changes. If you change it, the module can add a second item, change the wrong one or, with `purge`, delete items you wanted to keep. Run the task with `--check --diff` first.

## Use what a new OPNsense release adds

You don't have to wait for a new release of this collection. What to do depends on what is new in OPNsense:

| New in OPNsense | What to do |
|---|---|
| a field | add it to `fields`, under the name the API uses |
| a value for an existing field | use it |
| a field that holds a secret | add it to `fields` and to `secret_fields`. Otherwise its value can appear in the output and in a diff |
| a renamed field | use the new name. If it is a `lookup` field, set `lookup` too |
| a renamed action or a moved API path | [override](#override-a-part-of-a-preset) `actions`, `path` or `apply` |
| a new item type or settings page | write the options yourself, see [Use an API without a preset](#use-an-api-without-a-preset) |

For example, if a release adds a field `new_field` to the Unbound host overrides, you only add it to `fields`:

```yaml
- name: Keep a host override with the new field
  routerops.opnsense.item:
    preset: unbound_host_override
    items:
      - fields:
          hostname: nas
          domain: example.test
          rr: A
          server: 192.0.2.10
          new_field: value
```

To find the API name of a field, open the page in the OPNsense web interface, save a change, and look at the request in the network tab of the browser's developer tools. A wrong name does no harm. The task fails before it writes anything, also in check mode, and the message names similar fields.

If you use one playbook for firewalls on different releases, set a new field only on the firewalls that have it. On an older release the task fails with `field ... not found`.

## Refer to another item

Some fields take the UUID of another item, for example the category of a filter rule. Register the first task and read the UUID from its result:

```yaml
- name: Add the category
  routerops.opnsense.item:
    preset: firewall_category
    items:
      - fields:
          name: web
  register: category

- name: Allow HTTPS from LAN
  routerops.opnsense.item:
    preset: firewall_filter_rule
    items:
      - fields:
          interface: lan
          protocol: TCP
          destination_port: "443"
          categories: ["{{ category['outcomes'][0]['uuid'] }}"]
          description: Allow HTTPS
```

`outcomes` has one entry per listed item, in the same order. In check mode the UUID of an item that does not exist yet is null.

## Set and rotate a password

OPNsense never returns a password, so the module cannot compare it. That is why such fields go under `write_only`. By default the module sends them when it adds the item. Later it sends them only if another field changes too, so a new password alone is not sent.

To change a password, set `update_write_only: always` next to `items`:

```yaml
- name: Rotate the password of a user
  routerops.opnsense.item:
    preset: auth_user
    update_write_only: always
    items:
      - fields:
          name: jane
        write_only:
          password: "{{ new_password }}"
```

With `update_write_only: always`, the task writes every listed item that has `write_only` values and reports changed on every run. Keep it apart from your regular tasks and run it only to rotate a password.

## Call an action the modules do not cover

A few steps are actions, not items or settings, for example enabling IPsec. Use `ansible.builtin.uri`:

```yaml
- name: Enable IPsec
  ansible.builtin.uri:
    url: https://fw.example/api/ipsec/connections/toggle/1
    method: POST
    body_format: json
    body: {}
    url_username: "{{ opnsense_api_key }}"
    url_password: "{{ opnsense_api_secret }}"
    force_basic_auth: true
  register: ipsec
  failed_when: ipsec['json']['status'] | default(ipsec['json']['result']) | default('') | trim | lower != 'ok'
```

Check the answer as `failed_when` does in this example, because OPNsense often reports a failure with HTTP 200. Some actions answer with `status`, others with `result`.

## Use an API without a preset

`item` and `settings` also work with most APIs that have no preset yet. Leave out `preset` and set the options yourself. [core.md](core.md) lists the API controllers of OPNsense core, [plugins.md](plugins.md) those of the plugins.

| Option | Where to find it |
|---|---|
| `path` | the API path, listed in core.md or plugins.md |
| `actions` | the action names in core.md. For a plugin, look them up in its controller in `opnsense/plugins`. With `item`, leave out names that match its defaults (`search_item`, `get_item`, `add_item`, `set_item`, `del_item`). `searchItem` and `search_item` are the same action. `settings` uses `get` and `set`. Nearly every settings controller inherits these two, so core.md does not list them |
| `key` | the outermost name in the answer of `GET https://fw.example/api/<path>/<get action>`. Without access to an OPNsense firewall, read the controller. For `item`, `key` is the first argument of `getBase()`. For `settings`, it is the value of `$internalModelName`. If the settings are nested deeper, join the names with a dot, for example `unbound.general` |
| `lookup` | a field that is unique, usually the name or the description. The search action has to return it |
| `apply` | usually `<module>/service/reconfigure` for a service, `<path>/apply` for firewall rules and NAT, `<path>/reconfigure` for most others. A few areas apply on save and need no `apply` |

The API has to behave like the APIs that have presets. Check these rules before you use `item` or `settings` for it:

| Module | What the API must do |
|---|---|
| `item` | The search action returns all items under `rows`. Every row has a `uuid` and the `lookup` fields |
| `item` | The get action returns the fields of one item under `key`. Without a UUID it returns an empty item, which the module uses to check your field names before it adds one |
| `item` | The add and set actions answer `"result": "saved"`, the delete action `"result": "deleted"` |
| `settings` | The get action returns the current values under `key`, and the set action answers `"result": "saved"` |
| both | The set action accepts only the changed fields and keeps the others. If a controller needs a field on every update, list it in `always_send` (`item` only) |
| both | The get action returns every field you list. OPNsense returns a password as an empty value, so it goes under `write_only` |

If an API breaks one of these rules, do not use the modules for it. A single action, such as a start, a toggle or an import, works with [`ansible.builtin.uri`](#call-an-action-the-modules-do-not-cover). The old PHP pages of OPNsense have no API of this kind.

Run the task with `--check --diff` first, then run it on a test system.

## When a task fails

| Message | What to do |
|---|---|
| `authentication failed` | check the key and the secret |
| `is forbidden` | give the API user the privilege the area page names |
| `endpoint ... not found` | if the message names a plugin or an OPNsense version, install or update it. Without a preset, check `path` and `actions`. The plugin may be missing, or OPNsense is older than the area needs |
| `unknown preset` | check the name on the [area pages](areas/README.md). The message names similar presets |
| `field ... not found` | check the spelling. The message names similar fields. The field may also be newer than your OPNsense |
| `CERTIFICATE_VERIFY_FAILED` | see [Connect](#connect) |
| `write rejected by OPNsense` | `validations` in the result names the field and the reason |
| `matches several items` | two items have the same lookup value. Rename or delete one in OPNsense |
| `saved but not applied` | OPNsense saved the change but did not apply it, and a rerun does not apply it either. Fix the cause, run the task once with `force_apply: true`, then remove the option |
