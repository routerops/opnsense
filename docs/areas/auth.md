<!-- Generated from meta/areas/ by make docs; do not edit. -->
# Area `auth`

## Auth group

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `auth/group` |
| Key | `group` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: set` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | - |
| Write-only fields | - |
| Ordered fields | - |
| Always sent | `name` |
| Secret fields | - |
| Separators | - |
| Privileges | `page-system-usermanager` ("System: Access: Management", `api/auth/group/*`) |
| Minimum OPNsense | - |
| Plugin | - |

`priv` takes privilege IDs such as `page-diagnostics-ping`, `member` takes user IDs (`uid`). Every update sends `name`, because OPNsense syncs the system group only when the name is in the request. Never use `purge`: the list includes the built-in group `admins`.

### Fields

Read from `group` in [`Group.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Auth/Group.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `gid` | GidField |  |  |  |
| `name` | TextField | yes |  |  |
| `scope` | TextField | yes | `user` |  |
| `description` | DescriptionField |  |  |  |
| `priv` | PrivField, multiple |  |  |  |
| `member` | MemberField, multiple |  |  |  |
| `source_networks` | NetworkField |  |  |  |

### Examples

```yaml
- name: Add a group
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "auth/group"
    key: "group"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "set"
    always_send: ["name"]
    items:
      - fields:
          name: "rt_example"
          description: "routerops example"
          priv: ["page-diagnostics-ping"]

- name: Remove a group
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "auth/group"
    key: "group"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "set"
    always_send: ["name"]
    items:
      - fields:
          name: "rt_example"
        state: "absent"
```

## Auth user

| Setting | Value |
|---|---|
| Module | `routerops.opnsense.item` |
| Path | `auth/user` |
| Key | `user` |
| Actions | `add: add`, `del: del`, `get: get`, `search: search`, `set: set` |
| Lookup | `name` |
| Item ids | `uuid` |
| Apply | - |
| Write-only fields | `password` |
| Ordered fields | - |
| Always sent | `name` |
| Secret fields | `password`, `otp_seed` |
| Separators | - |
| Privileges | `page-system-usermanager` ("System: Access: Management", `api/auth/user/*`) |
| Minimum OPNsense | - |
| Plugin | - |

The API never returns `password`, so the module sets it when it creates the user. Rotate it with `update_write_only: always`. Every update sends `name`, because OPNsense syncs the system account only when the name is in the request. Never send `uid` or `apikeys`. `group_memberships` takes group GIDs. Never use `purge`. The list holds `root` and the API user, OPNsense refuses to delete them, and `purge` stops with an error there after deleting any user the search lists before them. The API returns the OTP seed.

### Fields

Read from `user` in [`User.xml`](https://github.com/opnsense/core/blob/26.7.11/src/opnsense/mvc/app/models/OPNsense/Auth/User.xml) of `opnsense/core`.

| Field | Type | Required | Default | Values |
|---|---|---|---|---|
| `uid` | UidField |  |  |  |
| `name` | UsernameField | yes |  |  |
| `disabled` | BooleanField | yes | `0` |  |
| `scope` | TextField | yes | `user` |  |
| `expires` | ExpiresField |  |  |  |
| `authorizedkeys` | StoreB64Field |  |  |  |
| `otp_seed` (secret) | TextField |  |  |  |
| `shell` | JsonKeyValueStoreField |  |  |  |
| `password` (write-only) (secret) | UpdateOnlyTextField |  |  |  |
| `scrambled_password` | BooleanField, not stored |  |  |  |
| `pwd_changed_at` | TextField |  |  |  |
| `landing_page` | TextField |  |  |  |
| `comment` | TextField |  |  |  |
| `email` | TextField |  |  |  |
| `apikeys` | ApiKeyField |  |  |  |
| `priv` | PrivField, multiple |  |  |  |
| `language` | JsonKeyValueStoreField |  |  |  |
| `group_memberships` | GroupMembershipField, multiple, not stored |  |  |  |
| `descr` | DescriptionField |  |  |  |
| `dashboard` | JsonField |  |  |  |
| `menu_favorites` | JsonField |  |  |  |

### Examples

```yaml
- name: Add a user
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "auth/user"
    key: "user"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "set"
    secret_fields: ["password", "otp_seed"]
    always_send: ["name"]
    items:
      - fields:
          name: "rt-example"
          descr: "routerops example"
        write_only:
          password: "EXAMPLE_PASSWORD"

- name: Remove a user
  routerops.opnsense.item:
    url: https://fw.example
    api_key: "{{ opnsense_api_key }}"
    api_secret: "{{ opnsense_api_secret }}"
    path: "auth/user"
    key: "user"
    lookup: ["name"]
    actions:
      add: "add"
      del: "del"
      get: "get"
      search: "search"
      set: "set"
    secret_fields: ["password", "otp_seed"]
    always_send: ["name"]
    items:
      - fields:
          name: "rt-example"
        state: "absent"
```
