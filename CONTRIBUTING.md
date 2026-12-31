# Contributing

[AGENTS.md](AGENTS.md) holds the rules for every contributor, and [docs/testing.md](docs/testing.md) describes the tests.

1. Install Python 3.12 and 3.13, `yq`, `jq` and `gitleaks` in the versions of `mise.toml` (`mise install` does this). Install `rsync` too. Then run `make venv` once.
2. Run `make check` before every commit.
3. Add a changelog fragment in `changelogs/fragments/` for every user-visible change.
4. Run the [integration tests](docs/testing.md#run-the-tests) your change affects on a test firewall, never on a production router, and fill in the "Integration tests" part of the pull request. Name the ones that did not run too.
5. Sign off every commit with `git commit -s`. With that line you confirm the [Developer Certificate of Origin](https://developercertificate.org/). There is no CLA.
6. Open a pull request to `main`. CI must be green before a merge, and pull requests are merged by rebase or squash.

## Add an entry to the area catalog

An area groups the item types and settings pages of one part of OPNsense. For example, `meta/areas/firewall.yml` holds all firewall entries. The steps below add one entry. The commits in [pull request 30](https://github.com/routerops/opnsense/pull/30) are examples.

1. Find the controller in [docs/core.md](docs/core.md) or [docs/plugins.md](docs/plugins.md). [Usage](docs/usage.md#use-an-api-without-a-preset) says where to find `path`, `key`, `actions`, `lookup` and `apply`.
2. Add the entry to `meta/areas/<area>.yml`, with at least one example. Start from `meta/areas/routes.yml`. The table below explains the keys that are not module options. `opnsense_docs_spec` in `tools/generate-docs.yml` lists every key an entry can have.
3. Remove the entry's line from `meta/uncovered.yml`.
4. Run `make fields ID=<id>`. It reads the fields from the model on GitHub.
5. Copy the test of a similar entry to `tests/integration/test-<id>-<module>.yml`. In the file name, write `-` instead of `_` in the ID. See [Writing a test](docs/testing.md#writing-a-test).
6. Run `make docs` and `make api-inventory`. `make api-inventory` needs `gh`.
7. Add a changelog fragment.
8. Run `make check`, and `make integration` on a [test firewall](docs/testing.md#test-firewall).

| Key | Value |
|---|---|
| ID of the entry | `<area>_<type>` in lowercase, for example `routes_static_route`. The area is the name of the file. A new file needs the licence header and `opnsense_areas:` |
| `model.file` | the model XML, relative to `src/opnsense/mvc/app/models/OPNsense/`. For a plugin, `plugin_dir` names its folder in `opnsense/plugins` |
| `model.node` | the path to the item or the settings inside the XML, with dots between the names |
| `privileges` | search for the API path in `ACL/ACL.xml` in the model's folder, then in `Core/ACL/ACL.xml`. Set `acl` to the folder where you found it and `pattern` to the matching pattern |
| `secret_fields` | every field that holds a secret OPNsense returns. `make docs` fails when a field name ends like a secret, such as `password` or `token`, and is neither here nor in `write_only` |
| `typical` | `true` puts the example into the module documentation too |

For the licences, see [Licence](README.md#licence) in the README.
