from datetime import datetime, timezone
from decimal import Decimal

from backend.app.repository import _json_value


def test_decimal_is_serialized_without_losing_decimal_precision():
    assert _json_value(Decimal("123456789012345.67")) == "123456789012345.67"


def test_datetime_is_serialized_as_iso_format():
    value = datetime(2026, 12, 14, 12, 30, tzinfo=timezone.utc)
    assert _json_value(value) == "2026-12-14T12:30:00+00:00"


def test_regular_values_are_returned_unchanged():
    assert _json_value(42) == 42
    assert _json_value("Inventory") == "Inventory"


def test_utc_datetime2():
    assert _json_value(datetime(2026, 12, 14, 12, 30)) == "2026-12-14T12:30:00Z"
