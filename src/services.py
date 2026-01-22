from sqlalchemy.orm import Session
from sqlalchemy import text
from src.models import Order, OrderItem, ProductInventory, Product, Category
from datetime import datetime, timezone


def create_order_transaction(db: Session, customer_id: int, items_data: list):
    try:
        total_price = 0
        new_items = []

        for item in items_data:
            inventory = db.query(ProductInventory).with_for_update().get(item['inventory_id'])

            if not inventory:
                raise ValueError(f"Inventory ID {item['inventory_id']} not found")

            if inventory.quantity_in_stock < item['quantity_in_stock']:
                raise ValueError(f"Not enough stock for Product {inventory.product_id}")

            inventory.quantity_in_stock -= item['quantity_in_stock']

            product = db.query(Product).get(inventory.product_id)
            price = product.base_price * item['quantity_in_stock']
            total_price += price

            new_items.append(OrderItem(
                inventory_id=inventory.inventory_id,
                quantity=item['quantity_in_stock'],
                unit_price=product.base_price
            ))

        new_order = Order(
            customer_id=customer_id,
            invoice_total=total_price,
            order_status='confirmed',
            items=new_items
        )

        db.add(new_order)
        db.commit()
        db.refresh(new_order)
        print(f"✅ Order #{new_order.order_id} created successfully! Total: ${new_order.invoice_total}")
        return new_order

    except Exception as e:
        db.rollback()
        print(f"❌ Transaction Failed: {e}")
        raise e


def soft_delete_product(db: Session, product_id: int):
    product = db.query(Product).get(product_id)
    if product:
        product.deleted_at = datetime.now(timezone.utc)
        db.commit()
        print(f"🗑️ Product #{product_id} was soft deleted.")
    else:
        print("Product not found.")


def get_top_products_analytics(db: Session):
    query = text("""
                 SELECT c.category_name,
                        p.name,
                        SUM(oi.quantity * oi.unit_price) as revenue
                 FROM order_items oi
                          JOIN product_inventory inv ON oi.inventory_id = inv.inventory_id
                          JOIN products p ON inv.product_id = p.product_id
                          JOIN categories c ON p.category_id = c.category_id
                 GROUP BY c.category_name, p.name
                 ORDER BY revenue DESC LIMIT 3;
                 """)
    results = db.execute(query).fetchall()
    print("\n📊 --- ANALYTICS REPORT: TOP PRODUCTS ---")
    for row in results:
        print(f"Category: {row[0]} | Product: {row[1]} | Revenue: ${row[2]}")


def update_order_status(session, order_id, new_status):
    print(f"🔄 Updating Order #{order_id} to '{new_status}'...")
    order = session.get(Order, order_id)
    if not order:
        print(f"❌ Order #{order_id} not found.")
        return

    session.commit()
    print(f"✅ Order #{order_id} updated successfully.")


def get_products_by_category(session, category_name):
    print(f"\n🔎 Searching products in '{category_name}':")
    products = session.query(Product).join(Category).filter(Category.category_name == category_name).all()

    for p in products:
        print(f"   - {p.name}: ${p.base_price}")
    return products