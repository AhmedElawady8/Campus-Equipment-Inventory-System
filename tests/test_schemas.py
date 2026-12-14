import pytest
from pydantic import ValidationError

from backend.app.schemas import AddCartonsRequest, TransferRequest


def test_transfer_request_accepts_valid_payload():
    request = TransferRequest(equipment_id=1, source_store_id=1, destination_store_id=3, quantity=20)
    assert request.quantity == 20


def test_transfer_request_rejects_same_store():
    with pytest.raises(ValidationError):
        TransferRequest(equipment_id=1, source_store_id=2, destination_store_id=2, quantity=5)


@pytest.mark.parametrize("quantity", [0, -1])
def test_transfer_request_rejects_non_positive_quantity(quantity):
    with pytest.raises(ValidationError):
        TransferRequest(equipment_id=1, source_store_id=1, destination_store_id=3, quantity=quantity)


@pytest.mark.parametrize("cartons", [0, 6, -2])
def test_carton_request_rejects_out_of_range_count(cartons):
    with pytest.raises(ValidationError):
        AddCartonsRequest(store_id=1, equipment_id=1, carton_count=cartons)


def test_carton_request_accepts_boundaries():
    assert AddCartonsRequest(store_id=1, equipment_id=1, carton_count=1)
    assert AddCartonsRequest(store_id=1, equipment_id=1, carton_count=5)
