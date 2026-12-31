# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: BSD-2-Clause
# Internal to routerops.opnsense, not a public API. It may change in any release.
# Connection options, client construction and dotted-key helpers shared by the modules.

from __future__ import annotations

from ansible.module_utils.basic import env_fallback

from ansible_collections.routerops.opnsense.plugins.module_utils._client import OPNsenseClient
from ansible_collections.routerops.opnsense.plugins.module_utils._fields import similar_names
from ansible_collections.routerops.opnsense.plugins.module_utils._presets import PRESETS

try:
    from ansible.module_utils.secrets import register_secrets
except ImportError:
    register_secrets = None

CONNECTION_ARGSPEC = dict(
    url=dict(type="str", required=True, fallback=(env_fallback, ["OPNSENSE_URL"])),
    api_key=dict(type="str", required=True, no_log=True, fallback=(env_fallback, ["OPNSENSE_API_KEY"])),
    api_secret=dict(type="str", required=True, no_log=True, fallback=(env_fallback, ["OPNSENSE_API_SECRET"])),
    validate_certs=dict(type="bool", default=True, fallback=(env_fallback, ["OPNSENSE_VALIDATE_CERTS"])),
    timeout=dict(type="int", default=30),
)

REQUIRED_ONE_OF = [("preset", "path"), ("preset", "key")]
PRESET_OPTIONS = (
    "path", "key", "lookup", "actions", "apply", "id_format", "always_send", "ordered_fields", "separators", "secret_fields",
)


def client_from_params(params):
    """Build an OPNsenseClient from the module's connection parameters."""
    return OPNsenseClient(
        params["url"],
        params["api_key"],
        params["api_secret"],
        validate_certs=params["validate_certs"],
        timeout=params["timeout"],
    )


def hide_values(module, values):
    """Redact values in everything the module returns. ansible-core 2.22 and later redact registered secrets, older releases no_log_values."""
    module.no_log_values.update(values)
    if register_secrets is not None:
        register_secrets(values)


def get_path(data, key):
    """Follow a dotted key through nested dicts and raise KeyError naming the key when a step is missing."""
    for part in key.split("."):
        if not isinstance(data, dict) or part not in data:
            raise KeyError(key)
        data = data[part]
    return data


def nest(key, value):
    """Wrap a value in nested dicts along a dotted key, the inverse of get_path."""
    for part in reversed(key.split(".")):
        value = {part: value}
    return value


def with_preset(module, name, defaults):
    """Return the module parameters with the preset filled in, or fail when the preset does not fit the module of this name.

    An option of the task wins. The task's actions and separators are merged into the preset's, and its secret_fields are added to them.
    Options set by neither take their value from defaults. Fails when force_apply has no apply path.
    """
    params = dict(module.params)
    preset = {}
    if params["preset"] is not None:
        preset = PRESETS.get(params["preset"])
        if preset is None:
            module.fail_json(msg="unknown preset '%s'%s" % (params["preset"], similar_names(params["preset"], PRESETS)))
        if preset["module"] != name:
            module.fail_json(msg="preset '%s' belongs to routerops.opnsense.%s" % (params["preset"], preset["module"]))
    for option in PRESET_OPTIONS:
        if option not in params:
            continue
        given, supplied = params[option], preset.get(option)
        if option in ("actions", "separators"):
            params[option] = dict(supplied or {}, **(given or {}))
        elif option == "secret_fields":
            params[option] = sorted(set(supplied or []) | set(given or []))
        elif given is None:
            params[option] = supplied if supplied is not None else defaults.get(option)
    if params["force_apply"] and not params["apply"]:
        module.fail_json(msg="force_apply needs an apply path; set apply or use a preset that has one")
    return params


def preset_needs(params, error):
    """Return the plugin or OPNsense version the preset needs as the end of the message for a missing endpoint, else an empty string."""
    preset = PRESETS.get(params["preset"], {})
    needs = []
    if "plugin" in preset:
        needs.append("the plugin %s" % preset["plugin"])
    if "min_version" in preset:
        needs.append("OPNsense %s or newer" % preset["min_version"])
    if error.status != 404 or not needs:
        return ""
    return "; the preset '%s' needs %s" % (params["preset"], " and ".join(needs))
