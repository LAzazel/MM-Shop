import sys
import os
from sqlalchemy import text

sys.path.append(os.path.join(os.path.dirname(__file__), '..'))

from src.database import SessionLocal, init_db
from src.models import Product, ProductInventory, Category, Order, Customer
from src.services import create_order_transaction, soft_delete_product, update_order_status


def demo_raw_sql_analytics(session):
    print(f"\n📊 5️⃣ Testing Complex Analytics (Raw SQL)...")

    print("\n   [Report A] Top Customers by Spend:")
    sql_top = text("""
                   SELECT c.first_name || ' ' || c.last_name AS customer_name,
                          SUM(o.invoice_total)               AS total_spent
                   FROM customers c
                            JOIN orders o ON c.customer_id = o.customer_id
                   GROUP BY c.customer_id, customer_name
                   ORDER BY total_spent DESC LIMIT 3;
                   """)
    results = session.execute(sql_top).fetchall()
    for row in results:
        print(f"      👤 {row.customer_name}: ${row.total_spent}")

    print("\n   [Report B] Product Price Analysis:")
    sql_price = text("""
                     SELECT p.name,
                            p.base_price,
                            (SELECT AVG(p2.base_price) FROM products p2 WHERE p2.category_id = p.category_id) AS avg_cat
                     FROM products p LIMIT 3;
                     """)
    results = session.execute(sql_price).fetchall()
    for row in results:
        print(f"      🏷️  {row.name}: ${row.base_price} (Avg: ${round(row.avg_cat, 2)})")


def main():
    print("--- 🚀 STARTING COURSEWORK DEMO ---")

    init_db()
    session = SessionLocal()

    try:
        if not session.query(Product).first():
            print("⚠️ Database is empty. Run tests first to populate data!")
            return

        print("\n🛒 1️⃣ Testing Transaction...")
        customer = session.query(Customer).first()
        inventory = session.query(ProductInventory).filter(ProductInventory.quantity_in_stock > 0).first()

        if inventory:
            items = [{"inventory_id": inventory.inventory_id, "quantity_in_stock": 1}]
            order = create_order_transaction(session, customer.customer_id, items)
            print(f"   ✅ Order #{order.order_id} created successfully! Total: ${order.invoice_total}")

            print(f"\n🔄 2️⃣ Testing Update Scenario (Order #{order.order_id})...")
            update_order_status(session, order.order_id, "Processing")

        else:
            print("   ⚠️ No inventory found to buy.")

        print("\n🗑️ 3️⃣ Testing Delete Scenario...")
        dummy_cat = session.query(Category).first()
        dummy_prod = Product(name="Temp Item2", description="Delete me", base_price=10,
                             category_id=dummy_cat.category_id)
        session.add(dummy_prod)
        session.flush()
        dummy_inv = ProductInventory(product_id=dummy_prod.product_id, size="S", color="None", quantity_in_stock=5)
        session.add(dummy_inv)
        session.commit()

        soft_delete_product(session, dummy_prod.product_id)

        print(f"\n🔎 4️⃣ Testing Simple Select...")
        expensive_products = session.query(Product).filter(Product.base_price > 50).limit(3).all()
        for p in expensive_products:
            print(f"   📦 Found: {p.name} - ${p.base_price}")

        demo_raw_sql_analytics(session)

    except Exception as e:
        print(f"❌ Error: {e}")
        session.rollback()
    finally:
        session.close()
        print("\n--- 🏁 DEMO FINISHED ---")


if __name__ == "__main__":
    main()