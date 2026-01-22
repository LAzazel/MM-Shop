import pytest
from src.models import Customer, Product, ProductInventory, Category, Order
from src.services import create_order_transaction, soft_delete_product, update_order_status


def create_test_data(session):
    category = Category(category_name="Test Category")
    session.add(category)
    session.flush()

    customer = Customer(
        first_name="Test",
        last_name="User",
        email="test@example.com",
        phone="1234567890",
        password_hash="hash"
    )
    session.add(customer)
    session.flush()

    product = Product(
        name="Test T-Shirt",
        description="A test shirt",
        base_price=100.00,
        category_id=category.category_id
    )
    session.add(product)
    session.flush()

    inventory = ProductInventory(
        product_id=product.product_id,
        size="M",
        color="Red",
        quantity_in_stock=10
    )
    session.add(inventory)
    session.commit()

    return customer, product, inventory


def test_create_order_success(db_session):
    customer, product, inventory = create_test_data(db_session)

    items = [
        {"inventory_id": inventory.inventory_id, "quantity_in_stock": 2}
    ]

    order = create_order_transaction(db_session, customer.customer_id, items)

    assert order is not None
    assert order.customer_id == customer.customer_id

    updated_inventory = db_session.get(ProductInventory, inventory.inventory_id)
    assert updated_inventory.quantity_in_stock == 8


def test_create_order_insufficient_stock(db_session):
    customer, product, inventory = create_test_data(db_session)

    items = [
        {"inventory_id": inventory.inventory_id, "quantity_in_stock": 20}
    ]

    with pytest.raises(ValueError):
        create_order_transaction(db_session, customer.customer_id, items)


def test_update_order_status(db_session):
    customer, product, inventory = create_test_data(db_session)
    items = [{"inventory_id": inventory.inventory_id, "quantity_in_stock": 1}]
    order = create_order_transaction(db_session, customer.customer_id, items)

    try:
        update_order_status(db_session, order.order_id, "Shipped")
    except Exception as e:
        pytest.fail(f"Update failed: {e}")


def test_soft_delete_product(db_session):
    customer, product, inventory = create_test_data(db_session)
    product_id = product.product_id

    soft_delete_product(db_session, product_id)

    db_session.refresh(product)

    assert product is not None
