# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# GNU General Public License v3.0+ (see LICENSES/GPL-3.0-or-later.txt or https://www.gnu.org/licenses/gpl-3.0.txt)
# Documentation fragment for the field options shared by item and settings.

from __future__ import annotations


class ModuleDocFragment:
    """Field options shared by the item and settings modules."""
    DOCUMENTATION = r"""
options:
  preset:
    description:
      - Name of a tested item type or settings singleton.
      - For example V(dnsmasq_domain_override) for M(routerops.opnsense.item) and V(unbound_general) for M(routerops.opnsense.settings).
      - It supplies O(path), O(key) and every other option that describes the API, so the task only names the wanted values.
      - An option set in the task wins over the preset.
      - O(secret_fields) of the task and the preset are added together, so a task cannot reveal a secret by accident.
      - Without it, set O(path) and O(key) and the other options yourself. This works for every MVC controller.
    type: str
    version_added: "1.0.0"
  force_apply:
    description:
      - Call O(apply) even if the task wrote nothing.
      - Use it once after a task failed with C(saved but not applied), then remove it.
      - The task reports changed on every run. In check mode, it reports changed but does not apply.
      - The task fails when neither O(apply) nor O(preset) names an apply action.
    type: bool
    default: false
    version_added: "1.0.0"
  secret_fields:
    description:
      - Fields that hold a secret OPNsense returns on read, such as a WireGuard private key or pre-shared key.
      - They are compared and written like any other field, but their values are masked in the diff, the return values and error messages.
      - Ansible logs the module arguments, these values included, to the syslog of the host the module runs on.
      - Set C(no_log) on the task or enable C(no_target_syslog) to keep them out of that log.
      - For a secret OPNsense never returns, such as a user password, use C(write_only) instead.
    type: list
    elements: str
    version_added: "1.0.0"
"""
