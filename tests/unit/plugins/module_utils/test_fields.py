# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later

from __future__ import annotations

import pytest

from ansible_collections.routerops.opnsense.plugins.module_utils._fields import (
    check_names,
    field_diff,
    flatten,
    nest_fields,
    normalize,
    similar_names,
    to_api,
    unknown_field,
)


def test_normalize_bool():
    assert normalize("1", True) is True
    assert normalize("0", True) is False


def test_normalize_int():
    assert normalize("9100", 9100) == 9100
    assert normalize("", 1) is None


def test_normalize_single_option():
    assert normalize({"a": {"value": "A", "selected": 0}, "b": {"value": "B", "selected": 1}}, "b") == "b"


def test_normalize_option_list_with_numeric_keys():
    read = [{"value": "zero", "selected": 0}, {"value": "one", "selected": 0}, {"value": "two", "selected": 1}]
    assert normalize(read, "2") == "2"
    assert normalize(read, 2) == 2
    assert normalize(read, ["2"]) == ["2"]
    assert not field_diff({"verb": read}, {"verb": "2"})


def test_normalize_multi_option():
    assert normalize({"a": {"selected": 1}, "b": {"selected": 1}, "c": {"selected": 0}}, ["a", "b"]) == ["a", "b"]


def test_normalize_list_ignores_order():
    assert field_diff({"x": {"a": {"selected": 1}, "b": {"selected": 1}}}, {"x": ["b", "a"]}) == {}


def test_normalize_comma_string_as_list():
    assert normalize("a,b", ["b", "a"]) == ["a", "b"]


def test_to_api():
    assert [to_api(True), to_api(False), to_api(["a", "b"]), to_api(9100), to_api(None), to_api("x")] == ["1", "0", "a,b", "9100", "", "x"]


def test_field_diff_reports_only_differences():
    assert field_diff({"enabled": "0", "listenport": "9100"}, {"enabled": True, "listenport": 9100}) == {"enabled": (False, True)}


def test_field_diff_missing_field_raises():
    with pytest.raises(KeyError):
        field_diff({"enabled": "0"}, {"enabeld": True})


def test_normalize_empty_select_forms():
    assert normalize([], "") == ""
    assert normalize(None, []) == []
    assert normalize({"": {"value": "none", "selected": 1}, "a": {"selected": 0}}, "") == ""


def test_normalize_string_field_returned_as_option_map():
    assert normalize({"10.0.0.5": {"value": "10.0.0.5", "selected": 1}}, "10.0.0.5") == "10.0.0.5"


def test_ordered_field_keeps_order():
    assert field_diff({"t": "10.0.0.2/32,10.0.0.1/32"}, {"t": ["10.0.0.1/32", "10.0.0.2/32"]}, ordered_fields=("t",)) != {}


def test_separator_per_field():
    assert field_diff({"content": "a\nb"}, {"content": ["b", "a"]}, separators={"content": "\n"}) == {}
    assert to_api(["a", "b"], "\n") == "a\nb"


def test_nested_fields_diff_and_nest():
    d = field_diff({"source": {"network": "any", "port": "", "not": "0"}}, {"source": {"network": "lan", "not": False}})
    assert d == {"source.network": ("any", "lan")}
    assert nest_fields({"source.network": "lan"}) == {"source": {"network": "lan"}}


def test_normalize_int_against_option_map():
    assert normalize({"0": {"selected": 0}, "3": {"selected": 1}}, 3) == 3


def test_field_diff_non_numeric_int_names_field():
    with pytest.raises(ValueError, match="loglevel"):
        field_diff({"loglevel": "abc"}, {"loglevel": 3})


def test_float_wanted_compares_as_string():
    assert field_diff({"ratio": "0.5"}, {"ratio": 0.5}) == {}


def test_string_wanted_against_list_read():
    assert normalize(["a", "b"], "a,b") == "a,b"


def test_flatten_nested():
    assert flatten({"source": {"network": "x", "port": 1}, "a": 2}) == {"source.network": "x", "source.port": 1, "a": 2}


def test_check_names_overlap():
    with pytest.raises(ValueError, match="field 's' is in both fields and write_only"):
        check_names({"a": 1, "s": ""}, {"s": "x"}, [], {})


def test_check_names_unknown_ordered():
    with pytest.raises(ValueError, match="unknown field 'nope' in ordered_fields"):
        check_names({"a": 1}, {}, ["nope"], {})


def test_check_names_accepts_write_only_separator():
    check_names({"a": 1}, {"s": "x"}, [], {"s": "\n"})


SECTION = {
    "address": "192.0.2.1",
    "Description": "private value",
    "source": {"network": "any", "port": ""},
    "type": {"host": {"value": "Host(s)", "selected": 1}},
}


@pytest.mark.parametrize(
    "name, expected",
    [
        ("adress", "field 'adress' not found in 'host'. Similar: address"),
        ("description", "field 'description' not found in 'host'. Similar: Description"),
        ("source.netwrk", "field 'source.netwrk' not found in 'host'. Similar: source.network"),
        ("sorce.network", "field 'sorce.network' not found in 'host'. Similar: source"),
        ("type.hots", "field 'type.hots' not found in 'host'"),
        ("address.x", "field 'address.x' not found in 'host'"),
        ("zzz", "field 'zzz' not found in 'host'"),
    ],
)
def test_unknown_field_names_similar_fields(name, expected):
    assert unknown_field(name, "host", SECTION) == expected


def test_similar_names_at_most_three():
    assert similar_names("ab1", ["ab2", "ab3", "ab4", "ab5"]).count(",") == 2
