# Usage

How to connect, which module to use, and what to do when a task fails. The values for each part of OPNsense are on the [area pages](areas/README.md). `ansible-doc routerops.opnsense.item` and `ansible-doc routerops.opnsense.settings` explain every option.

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
    # the block from an area page goes here, indented by four spaces
```

The connection then applies to every task of the play. The `module_defaults` of a block from an area page add to it. Instead of the three options you can set the environment variables `OPNSENSE_URL`, `OPNSENSE_API_KEY` and `OPNSENSE_API_SECRET`.

If OPNsense uses a self-signed certificate, install its CA on the host the task runs on. `validate_certs: false` turns the check off and is only for test systems.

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

Both modules compare your fields with the values in OPNsense and write only if a field differs. If `apply` is set, they apply once, after all writes. In check mode, changed means that the task would write.

Before you use `purge`, read "Good to know" on the area page and run the task with `--check`. Some areas list items that OPNsense created itself.

Some parts of OPNsense need both modules. Dnsmasq, for example, has its general settings (`settings`) and its hosts, ranges and options (`item`). They are on the same area page.

## Refer to another item

Some fields take the UUID of another item, for example the category of a filter rule. Register the first task and read the UUID from its result:

```yaml
- name: Add the category
  routerops.opnsense.item:
    path: firewall/category
    key: category
    lookup: [name]
    always_send: [name]
    items:
      - fields:
          name: web
  register: category

- name: Allow HTTPS from LAN
  routerops.opnsense.item:
    path: firewall/filter
    key: rule
    lookup: [description]
    actions:
      search: searchRule
      get: getRule
      add: addRule
      set: setRule
      del: delRule
    apply: firewall/filter/apply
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
    path: auth/user
    key: user
    lookup: [name]
    always_send: [name]
    actions:
      search: search
      get: get
      add: add
      set: set
      del: del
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

## Use an API without an area page

`item` and `settings` also work with most APIs that have no area page yet. [core.md](core.md) lists the API controllers of OPNsense core, [plugins.md](plugins.md) those of the plugins.

| Option | Where to find it |
|---|---|
| `path` | the API path in the table |
| `actions` | the action names in core.md. For a plugin, look them up in its controller in `opnsense/plugins`. With `item`, leave out names that match its defaults (`search_item`, `get_item`, `add_item`, `set_item`, `del_item`). `searchItem` and `search_item` are the same action. `settings` uses `get` and `set`. Nearly every settings controller inherits these two, so core.md does not list them |
| `key` | the outermost name in the answer of `GET https://fw.example/api/<path>/<get action>`. Without access to an OPNsense, read the controller. For `item`, `key` is the first argument of `getBase()`. For `settings`, it is the value of `$internalModelName`. If the settings are nested deeper, join the names with a dot, for example `unbound.general` |
| `lookup` | a field that is unique, usually the name or the description. The search action has to return it |
| `apply` | usually `<module>/service/reconfigure` for a service, `<path>/apply` for firewall rules and NAT, `<path>/reconfigure` for most others. A few areas apply on save and need none |

Run the task with `--check --diff` first, then on a test system.

## When a task fails

| Message | What to do |
|---|---|
| `authentication failed` | check the key and the secret |
| `is forbidden` | give the API user the privilege the area page names |
| `endpoint ... not found` | check `path` and `actions`. The plugin may be missing, or OPNsense is older than the area needs |
| `CERTIFICATE_VERIFY_FAILED` | see [Connect](#connect) |
| `write rejected by OPNsense` | `validations` in the result names the field and the reason |
| `matches several items` | two items have the same lookup value. Rename or delete one in OPNsense |
| `saved but not applied` | OPNsense saved the change but did not apply it, and a rerun does not apply it either. Fix the cause, then call the path in the message as shown in [Call an action the modules do not cover](#call-an-action-the-modules-do-not-cover) |
