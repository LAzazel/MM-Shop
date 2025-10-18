CREATE DATABASE clothing_store;

\c clothing_store;

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(50) NOT NULL DEFAULT 'Україна',
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    base_price NUMERIC(10,2) NOT NULL CHECK (base_price > 0),
    category_id INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE product_inventory (
    inventory_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    size VARCHAR(10) NOT NULL,
    color VARCHAR(50) NOT NULL,
    quantity_in_stock INTEGER NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    sku VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(product_id, size, color)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    invoice_total NUMERIC(10,2) NOT NULL CHECK (invoice_total >= 0),
    order_status VARCHAR(20) DEFAULT 'pending' CHECK (
        order_status IN ('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled')
    ),
    payment_required BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    inventory_id INTEGER NOT NULL REFERENCES product_inventory(inventory_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    amount_paid NUMERIC(10,2) NOT NULL CHECK (amount_paid != 0),
    payment_method VARCHAR(20) NOT NULL CHECK (
        payment_method IN ('card', 'cash', 'paypal', 'bank_transfer')
    ),
    payment_status VARCHAR(20) DEFAULT 'pending' CHECK (
        payment_status IN ('pending', 'completed', 'failed', 'refunded')
    ),
    transaction_id VARCHAR(100) UNIQUE,
    paid_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE shipments (
    shipment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    address_id INTEGER NOT NULL REFERENCES addresses(address_id) ON DELETE RESTRICT,
    tracking_number VARCHAR(100),
    shipped_at TIMESTAMP,
    delivered_at TIMESTAMP,
    shipment_status VARCHAR(20) DEFAULT 'pending' CHECK (
        shipment_status IN ('pending', 'shipped', 'in_transit', 'delivered', 'failed')
    ),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE return_refunds (
    return_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE RESTRICT,
    payment_id INTEGER REFERENCES payments(payment_id) ON DELETE SET NULL,
    reason TEXT NOT NULL,
    return_status VARCHAR(20) DEFAULT 'requested' CHECK (
        return_status IN ('requested', 'approved', 'rejected', 'completed')
    ),
    refund_amount NUMERIC(10,2) CHECK (refund_amount >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMP
);

CREATE TABLE return_items (
    return_item_id SERIAL PRIMARY KEY,
    return_id INTEGER NOT NULL REFERENCES return_refunds(return_id) ON DELETE CASCADE,
    order_item_id INTEGER NOT NULL REFERENCES order_items(order_item_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    refund_amount NUMERIC(10,2) CHECK (refund_amount >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE wishlists (
    wishlist_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, product_id)
);

CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id) ON DELETE SET NULL,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, product_id)
);


INSERT INTO categories (category_name) VALUES
('Футболки'),
('Джинси'),
('Сукні'),
('Взуття'),
('Аксесуари');

INSERT INTO customers (first_name, last_name, email, phone, password_hash) VALUES
('Іван', 'Петренко', 'ivan@example.com', '+380501234567', 'hash1'),
('Марія', 'Коваленко', 'maria@example.com', '+380671234568', 'hash2'),
('Олександр', 'Шевченко', 'olexandr@example.com', '+380931234569', 'hash3'),
('Наталія', 'Бойко', 'natalia@example.com', '+380631234570', 'hash4'),
('Андрій', 'Мельник', 'andriy@example.com', '+380991234571', 'hash5');

INSERT INTO addresses (customer_id, address_line1, city, postal_code, is_primary) VALUES
(1, 'вул. Хрещатик, 25, кв. 10', 'Київ', '01001', TRUE),
(1, 'просп. Перемоги, 42, кв. 5', 'Київ', '03045', FALSE),
(2, 'вул. Сахарова, 15', 'Львів', '79000', TRUE),
(3, 'вул. Гагаріна, 8, оф. 304', 'Одеса', '65000', TRUE),
(4, 'просп. Миру, 33, кв. 12', 'Харків', '61000', TRUE);

INSERT INTO products (name, description, base_price, category_id) VALUES
('Футболка Basic Cotton', 'Зручна бавовняна футболка класичного крою', 350.00, 1),
('Джинси Slim Fit', 'Стильні джинси slim fit з еластичної тканини', 1200.00, 2),
('Сукня літня кльош', 'Легка літня сукня з кльошом, ідеальна для літа', 850.00, 3),
('Кросівки спортивні', 'Зручні кросівки для щоденного носіння', 1500.00, 4),
('Сонцезахороні окуляри', 'Стильні сонцезахороні окуляри з UV захистом', 450.00, 5);

INSERT INTO product_inventory (product_id, size, color, quantity_in_stock, sku) VALUES
(1, 'S', 'Білий', 25, 'TSHIRT-S-WHITE'),
(1, 'M', 'Білий', 30, 'TSHIRT-M-WHITE'),
(1, 'L', 'Чорний', 20, 'TSHIRT-L-BLACK'),
(2, 'M', 'Синій', 15, 'JEANS-M-BLUE'),
(2, 'L', 'Синій', 12, 'JEANS-L-BLUE'),
(3, 'S', 'Рожевий', 8, 'DRESS-S-PINK'),
(3, 'M', 'Блакитний', 10, 'DRESS-M-BLUE'),
(4, '42', 'Чорний', 20, 'SHOES-42-BLACK'),
(4, '43', 'Білий', 18, 'SHOES-43-WHITE'),
(5, 'Універсальний', 'Чорний', 50, 'GLASSES-BLACK');

INSERT INTO orders (customer_id, invoice_total, order_status, payment_required) VALUES
(1, 350.00, 'delivered', TRUE),
(2, 2050.00, 'shipped', TRUE),
(3, 850.00, 'processing', TRUE),
(1, 1200.00, 'confirmed', FALSE), -- Оплата при отриманні
(4, 450.00, 'pending', TRUE);

INSERT INTO order_items (order_id, inventory_id, quantity, unit_price) VALUES
(1, 1, 1, 350.00),
(2, 4, 1, 1200.00),
(2, 8, 1, 1500.00),
(3, 6, 1, 850.00),
(4, 5, 1, 1200.00),
(5, 10, 1, 450.00);

INSERT INTO payments (order_id, customer_id, amount_paid, payment_method, payment_status, transaction_id) VALUES
(1, 1, 350.00, 'card', 'completed', 'TXN001'),
(2, 2, 2050.00, 'paypal', 'completed', 'TXN002'),
(3, 3, 850.00, 'bank_transfer', 'completed', 'TXN003'),
(5, 4, 450.00, 'card', 'pending', NULL);

INSERT INTO shipments (order_id, address_id, tracking_number, shipment_status) VALUES
(1, 1, 'NP20450012345678', 'delivered'),
(2, 3, 'NP20450012345679', 'shipped'),
(3, 4, 'NP20450012345680', 'in_transit');

INSERT INTO return_refunds (order_id, payment_id, reason, return_status, refund_amount) VALUES
(1, 1, 'Не підійшов розмір', 'completed', 350.00);

INSERT INTO return_items (return_id, order_item_id, quantity, refund_amount) VALUES
(1, 1, 1, 350.00);

INSERT INTO wishlists (customer_id, product_id) VALUES
(1, 3),
(1, 5),
(2, 1),
(3, 4),
(4, 2);

INSERT INTO reviews (customer_id, product_id, rating, comment_text) VALUES
(1, 1, 4, 'Якісна футболка, але дала усідку після першого прання'),
(2, 2, 5, 'Чудові джинси, дуже зручні і добре сидять'),
(3, 3, 5, 'Супер сукня! Дуже пасує і якість відмінна'),
(1, 4, 3, 'Кросівки непогані, але підошва швидко зносилась'),
(4, 5, 4, 'Стильні окуляри, гарний захист від сонця');


SELECT 'categories' as table_name, COUNT(*) as row_count FROM categories
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'addresses', COUNT(*) FROM addresses
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_inventory', COUNT(*) FROM product_inventory
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'shipments', COUNT(*) FROM shipments
UNION ALL SELECT 'return_refunds', COUNT(*) FROM return_refunds
UNION ALL SELECT 'return_items', COUNT(*) FROM return_items
UNION ALL SELECT 'wishlists', COUNT(*) FROM wishlists
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
ORDER BY table_name;

SELECT o.order_id, o.invoice_total, o.order_status, o.payment_required,
       p.amount_paid, p.payment_status
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
ORDER BY o.order_id;

SELECT p.name, pi.size, pi.color, pi.quantity_in_stock
FROM products p
JOIN product_inventory pi ON p.product_id = pi.product_id
ORDER BY p.name, pi.size;