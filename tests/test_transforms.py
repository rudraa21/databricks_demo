import pytest

from transforms import is_known_region, line_amount, normalize_region, parse_regions


def test_normalize_region():
    assert normalize_region(" north ") == "NORTH"
    assert normalize_region("") is None
    assert normalize_region(None) is None


def test_is_known_region():
    assert is_known_region("west")
    assert not is_known_region("Central")
    assert not is_known_region(None)


def test_line_amount():
    assert line_amount(3, 20.0) == 60.0
    assert line_amount(None, 10.0) == 0.0
    with pytest.raises(ValueError):
        line_amount(-1, 10.0)


def test_parse_regions():
    assert parse_regions('["north", "SOUTH", "North"]') == ["NORTH", "SOUTH"]
    with pytest.raises(ValueError):
        parse_regions("[]")
