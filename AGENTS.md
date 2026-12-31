# routerops.opnsense: standards

Single source of rules for every contributor and agent. `CLAUDE.md` imports this file.

## Gate

`make venv` once, then `make check` before every commit: `ansible-lint` (production profile), `ansible-test sanity` and `ansible-test units` on the newest and the oldest supported ansible-core (`requirements-dev.txt`, `requirements-oldest.txt`), gitleaks, `antsibull-changelog lint`, `reuse lint`, the tests of the repository tools, `make coverage-check` (every API controller has a catalog entry or a reason), `make manual-checks` (no fact without a test is due for a new check), `make docs-check` (the generated docs match the catalog, otherwise run `make docs`) and `make docs-examples` (the preset examples in `README.md` and `docs/usage.md` match the catalog). The integration tests run only against a firewall that exists for tests (`docs/testing.md`), never against a production router.

## Rules

| Rule | Detail |
|---|---|
| Licences | `plugins/module_utils/` BSD-2-Clause, everything else GPL-3.0-or-later. Every file starts with an `SPDX-FileCopyrightText: routerops.opnsense contributors` and an `SPDX-License-Identifier` comment, or is covered by `REUSE.toml`. No code copied from `oxlorg.opnsense` or `matthew-on-git/terraform-provider-opnsense`, facts and ideas only, each fact re-checked against `opnsense/core` or `opnsense/plugins`. Contributions under the DCO, no CLA |
| Dependencies | every dependency pinned to an exact version (`requirements-*.txt`, `mise.toml`, actions by commit SHA). Renovate bumps them |
| API results | a write succeeds on `result == "saved"` (delete: `"deleted"`), an action on `status` `ok`, or on `result` `ok` when the answer has no `status` (OpenVPN, WireGuard). Never trust the HTTP code. Show `validations` and `status_msg` on failure |
| Module behaviour | check mode never writes. `changed` only on a real write. One apply per call, only after a write or with `force_apply`. `--diff` per field. Secrets carry `no_log` and never reach a diff |
| Ansible style | see "Ansible" below |
| Tests | TDD: a test fails before the code exists. A new check or assert counts only after it failed once against a real fault. Check mode must not fail on a fresh target, a rerun shows `changed=0`. A documented fact without a possible test goes into `meta/manual-checks.yml` |
| Modules | full `DOCUMENTATION`, `EXAMPLES`, `RETURN`. Generated tables are never edited by hand |
| Area catalog | one file per area in `meta/areas/`, merged into `build/areas.yml` by `make catalog`. A few examples marked `typical: true` go into the module `EXAMPLES`, all of them into `docs/areas/`. A writable controller or item type without an entry has its reason in `meta/uncovered.yml` (`make coverage-check`) |
| Comments | see "Ansible" below |
| Docs | English. One fact in one place. Tables over long lists. No hard-wrapped prose. ASCII `->` arrows |
| Changes | every user-visible change gets a fragment in `changelogs/fragments/`. Commit at logical checkpoints. A human reviews every change, except patch updates of the development tools, which Renovate merges when CI is green |
| Confirm first | publishing to Galaxy, pushing tags, pushing to a shared branch, anything destructive or outward-facing |
| Language | code, comments, commits and docs in English. Chat in the language the user writes in |

## Ansible

Every module, playbook and role follows Tier A (the official Ansible documentation: `ansible_tips_tricks.rst`, `collection_requirements.rst`, `developing_modules_best_practices.rst`, `developing_modules_documenting.rst`, the ansible-lint `production` profile) and Tier B (the Red Hat CoP [Automation Good Practices](https://github.com/redhat-cop/automation-good-practices)). There are no project rules on top of the two tiers. Tier B wins wherever it disagrees with Tier A. Where Tier B contradicts itself, this file picks one side: playbook files use `{verb}-{noun}.yml` with hyphens (CoP naming conventions), not `snake_case` (CoP coding style).

### Modules and collection

| Rule | Source | Enforced by |
|---|---|---|
| Python follows PEP 8. Every function has a docstring and every file a header comment stating its intent. A function name says what it does | A, B | `pep8` sanity test. The rest by review |
| `DOCUMENTATION`: descriptions start with a capital and end with a period, `short_description` without one. Check and diff mode go under `attributes`, never `notes`. Use formatting macros (`O()`, `V()`, `RV()`, `C()`) and FQCN in `seealso`. `version_added` is the quoted collection version | A | `validate-modules`. The rest by review |
| `EXAMPLES`: every task named, capitalised, no trailing period, FQCN, `true`/`false`, `state:` set where the module has a default, secrets start with `EXAMPLE`. Each example is exercised by an integration test | A | review |
| Options shared by several modules live in one doc fragment under `plugins/doc_fragments/` | A | review |
| A `module_utils` file only the collection uses is marked internal and its name starts with `_`. Making a public util private later is a breaking change | A | review |
| `no_log=True` on every secret option. `no_log=False` on an option whose name only looks secret. Never ignore `validate-modules:no-log-needed` | A | `validate-modules` |
| Modules are idempotent and declarative (`present`/`absent`), return useful data even when nothing changed, and keep the return structure stable | A | unit and integration tests |
| Errors fail with a clear `msg` naming the field, path or value at fault. No traceback, no catch-all `except`, no `print`, `sys.exit()` or stderr | A, B | review |
| Every entry in `tests/sanity/ignore-*.txt` carries a reason. The `validate-modules` checks Tier A forbids ignoring are never ignored | A | review |
| Sanity and units run against every supported ansible-core release (`requires_ansible`) | A | CI matrix. `make check` runs the newest and the oldest |
| SemVer: a patch release only fixes bugs, a minor release may add features and deprecations, only a major release breaks. The README states this, the supported ansible-core versions and the licences | A | review |

### Playbooks, tasks and roles

| Rule | Source | Enforced by |
|---|---|---|
| Avoid comments in playbooks. A descriptive task name says what a task does, and variables are explained in `defaults` and `vars` | B | review |
| FQCN for every module. Every play, task and block is named, capitalised, in the imperative, saying what it does | A, B | `fqcn`, `name[missing]`, `name[play]`, `name[casing]`, `name[unique]`. Blocks and the imperative by review |
| No variable in a play name. No loop variable in a task name. Any other variable only at the end of a task name | B | `name[template]` checks the position only. The rest by review |
| Bracket notation for key access: `x['stdout']`, not `x.stdout` | B | review |
| `\| bool` on a bare variable in `when`. `\| int`, `\| float` or `\| bool` on a caller-supplied variable before arithmetic or comparison | B | review |
| A YAML string containing `{` or `}` is tagged `!unsafe` (or `{{ '{{ x }}' }}` for one literal). A `.j2` template uses `{% raw %}` | A, B | review |
| `state:` set explicitly where the module has a default | A | review |
| A module instead of `command` or `shell` where one exists, `command` before `shell`. Every `command` or `shell` task has a one-line comment saying why, `changed_when:`, and `check_mode:` where it only reads | A, B | `command-instead-of-module`, `command-instead-of-shell`, `no-changed-when`, `risky-shell-pipe`. The comment by review |
| File modes set and quoted. No `state: latest` | A | `risky-file-permissions`, `risky-octal`, `package-latest` |
| `no_log: true` on tasks a secret passes through. `diff: false` where a secret would land in a diff | A | review |
| `debug` tasks set a `verbosity:` that fits the message | B | review |
| YAML: two-space indent with indented list items, `.yml` not `.yaml`, YAML-style arguments not `key=value`, `>-` not `>`, a long `and` in `when` as a list, one space inside `{{ }}` | B | ansible-lint `yaml`. The rest by review |
| Beware of `ignore_errors: true`, especially in tests. Avoid `set_fact` and use the smallest variable scope | B | review |
| Playbook files are named `{verb}-{noun}.yml` with hyphens, after what they do (`test-firewall-alias-item.yml`) | B | review |
| A role has a lowercase name with `_`, no `-`. Inputs go in `defaults/main.yml` with the `<role>_` prefix, and an input without a safe default is left commented out. Every input is in `meta/argument_specs.yml`. Internal variables (`register`, `set_fact`, `loop_var`) take `__<role>_`. Task names in a file other than `main.yml` start with `<file stem> \| `. Templates end in `.j2` and start with `{{ ansible_managed \| comment }}`. The role works in check mode and has a `README.md` | A, B | `var-naming`, `role-name`. The rest by review |

## Confirm first

Never publish to Galaxy, push tags or run integration tests against anything but a test firewall without a maintainer's confirmation.
