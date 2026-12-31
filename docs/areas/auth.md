<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `auth`

## Auth group

Module: `routerops.opnsense.item`, preset: `auth_group`. The API user needs the privilege "System: Access: Management" (`page-system-usermanager`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a group
  routerops.opnsense.item:
    preset: auth_group
    items:
      - fields:
          name: "rt_example"
          description: "routerops example"
          priv: ["page-diagnostics-ping"]

- name: Remove a group
  routerops.opnsense.item:
    preset: auth_group
    items:
      - fields:
          name: "rt_example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

### Good to know

`priv` takes privilege IDs such as `page-diagnostics-ping`, `member` takes user IDs (`uid`). Every update sends `name`, because OPNsense syncs the system group only when the name is in the request. Never use `purge`: the list includes the built-in group `admins`.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `group` in [`Group.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Auth/Group.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `gid` | |  |  | GidField |
| `name` | yes |  |  | TextField |
| `scope` | | `user` |  | TextField |
| `description` | |  |  | DescriptionField |
| `priv` | |  |  | PrivField, multiple |
| `member` | |  |  | MemberField, multiple |
| `source_networks` | |  |  | NetworkField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `auth/group` | the API controller |
| `key` | `group` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `set`, del: `del` | the API action names |
| `always_send` | `name` | fields the module sends with every update, even if they did not change |

## Auth user

Module: `routerops.opnsense.item`, preset: `auth_user`. The API user needs the privilege "System: Access: Management" (`page-system-usermanager`). [Usage](../usage.md) shows how to connect.

```yaml
- name: Add a user
  routerops.opnsense.item:
    preset: auth_user
    items:
      - fields:
          name: "rt-example"
          descr: "routerops example"
        write_only:
          password: "EXAMPLE_PASSWORD"

- name: Remove a user
  routerops.opnsense.item:
    preset: auth_user
    items:
      - fields:
          name: "rt-example"
        state: "absent"
```

Put your own values under `items`. One task can hold several items.

The module finds an existing item by `name`. The value must be unique. If you change it, the module adds a second item and does not rename the first.

`password` goes under `write_only`, not under `fields`, because OPNsense never returns it. [Usage](../usage.md#set-and-rotate-a-password) shows how to change it later.

### Good to know

A new user needs a `password`. An API key with this privilege can manage every user and their privileges, so protect it like the key of an administrator. Every update sends `name`, because OPNsense syncs the system account only when the name is in the request. Never send `uid` or `apikeys`. `group_memberships` takes group GIDs. Never use `purge`. The list holds `root` and the API user, OPNsense refuses to delete them, and `purge` stops with an error there after deleting any user the search lists before them. The API returns the OTP seed.

### Fields

For a new item, set the fields marked "yes". OPNsense fills in the default for all other fields. The list comes from `user` in [`User.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Auth/User.xml).

| Field | You must set | Default | Values | Type |
|---|---|---|---|---|
| `uid` | |  |  | UidField |
| `name` | yes |  |  | UsernameField |
| `disabled` | | `0` |  | BooleanField |
| `scope` | | `user` |  | TextField |
| `expires` | |  |  | ExpiresField |
| `authorizedkeys` | |  |  | StoreB64Field |
| `otp_seed` (secret) | |  |  | TextField |
| `shell` | |  |  | JsonKeyValueStoreField |
| `password` (write-only) (secret) | |  |  | UpdateOnlyTextField |
| `scrambled_password` | |  |  | BooleanField, not stored |
| `pwd_changed_at` | |  |  | TextField |
| `landing_page` | |  |  | TextField |
| `comment` | |  |  | TextField |
| `email` | |  |  | TextField |
| `apikeys` | |  |  | ApiKeyField |
| `priv` | |  |  | PrivField, multiple |
| `language` | |  |  | JsonKeyValueStoreField |
| `group_memberships` | |  |  | GroupMembershipField, multiple, not stored |
| `descr` | |  |  | DescriptionField |
| `dashboard` | |  |  | JsonField |
| `menu_favorites` | |  |  | JsonField |

### What the preset sets

You need these values only to [override a part of the preset](../usage.md#override-a-part-of-a-preset).

| Option | Value | What it does |
|---|---|---|
| `path` | `auth/user` | the API controller |
| `key` | `user` | the name under which its answers hold the data |
| `lookup` | `name` | how the module finds an existing item |
| `actions` | search: `search`, get: `get`, add: `add`, set: `set`, del: `del` | the API action names |
| `secret_fields` | `password`, `otp_seed` | fields the module hides in its output |
| `always_send` | `name` | fields the module sends with every update, even if they did not change |
