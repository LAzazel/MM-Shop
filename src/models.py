from sqlalchemy import Column, Integer, String, Numeric, ForeignKey, Boolean, TIMESTAMP, Text
from sqlalchemy.orm import relationship
from src.database import Base
from datetime import datetime


class Category(Base):
    __tablename__ = 'categories'
    category_id = Column(Integer, primary_key=True)
    category_name = Column(String, unique=True)
    products = relationship("Product", back_populates="category")


class Product(Base):
    __tablename__ = 'products'
    product_id = Column(Integer, primary_key=True)
    name = Column(String, unique=True)
    base_price = Column(Numeric(10, 2))
    category_id = Column(Integer, ForeignKey('categories.category_id'))
    is_active = Column(Boolean, default=True)
    deleted_at = Column(TIMESTAMP, nullable=True)
    description = Column(Text)
    category = relationship("Category", back_populates="products")
    inventory = relationship("ProductInventory", back_populates="product", cascade="all, delete-orphan")


class ProductInventory(Base):
    __tablename__ = 'product_inventory'
    inventory_id = Column(Integer, primary_key=True)
    product_id = Column(Integer, ForeignKey('products.product_id'))
    quantity_in_stock = Column(Integer)
    product = relationship("Product", back_populates="inventory")
    size = Column(String)
    color = Column(String)


class Customer(Base):
    __tablename__ = 'customers'
    customer_id = Column(Integer, primary_key=True)
    first_name = Column(String)
    last_name = Column(String)
    email = Column(String)
    phone = Column(String)
    password_hash = Column(String)
    orders = relationship("Order", back_populates="customer")


class Order(Base):
    __tablename__ = 'orders'
    order_id = Column(Integer, primary_key=True)
    customer_id = Column(Integer, ForeignKey('customers.customer_id'))
    invoice_total = Column(Numeric(10, 2))
    order_status = Column(String, default='pending')
    created_at = Column(TIMESTAMP, default=datetime.utcnow)

    customer = relationship("Customer", back_populates="orders")
    items = relationship("OrderItem", back_populates="order")


class OrderItem(Base):
    __tablename__ = 'order_items'
    order_item_id = Column(Integer, primary_key=True)
    order_id = Column(Integer, ForeignKey('orders.order_id'))
    inventory_id = Column(Integer, ForeignKey('product_inventory.inventory_id'))
    quantity = Column(Integer)
    unit_price = Column(Numeric(10, 2))

    order = relationship("Order", back_populates="items")