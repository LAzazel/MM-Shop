DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
SET search_path TO public;

CREATE TABLE IF NOT EXISTS categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    password_salt VARCHAR(255),
    password_algo VARCHAR(50) DEFAULT 'bcrypt',
    password_params JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(50) NOT NULL DEFAULT 'Україна',
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, address_line1)
);

CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE,
    description TEXT,
    base_price NUMERIC(10,2) NOT NULL CHECK (base_price > 0),
    category_id INTEGER NOT NULL REFERENCES categories(category_id) ON DELETE RESTRICT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS product_inventory (
    inventory_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    size VARCHAR(50) NOT NULL,
    color VARCHAR(50) NOT NULL,
    quantity_in_stock INTEGER NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    sku VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(product_id, size, color)
);

CREATE TABLE IF NOT EXISTS orders (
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

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    inventory_id INTEGER NOT NULL REFERENCES product_inventory(inventory_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(order_id, inventory_id)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE RESTRICT,
    amount_paid NUMERIC(10,2) NOT NULL CHECK (amount_paid != 0),
    payment_method VARCHAR(20) NOT NULL CHECK (
        payment_method IN ('card', 'paypal', 'bank_transfer')
    ),
    payment_status VARCHAR(20) DEFAULT 'pending' CHECK (
        payment_status IN ('pending', 'completed', 'failed', 'refunded')
    ),
    transaction_id VARCHAR(100) UNIQUE,
    idempotency_key VARCHAR(100),
    transaction_attempt INTEGER DEFAULT 0,
    paid_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS payment_attempts (
    attempt_id SERIAL PRIMARY KEY,
    payment_id INTEGER REFERENCES payments(payment_id) ON DELETE CASCADE,
    attempt_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    attempt_status VARCHAR(20) CHECK (attempt_status IN ('pending','succeeded','failed')) DEFAULT 'pending',
    transaction_id VARCHAR(100),
    error_message TEXT
);

CREATE TABLE IF NOT EXISTS shipments (
    shipment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    address_id INTEGER NOT NULL REFERENCES addresses(address_id) ON DELETE RESTRICT,
    tracking_number VARCHAR(100) UNIQUE,
    shipped_at TIMESTAMP,
    delivered_at TIMESTAMP,
    shipment_status VARCHAR(20) DEFAULT 'pending' CHECK (
        shipment_status IN ('pending', 'shipped', 'in_transit', 'delivered', 'failed')
    ),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS refunds (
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

CREATE TABLE IF NOT EXISTS refund_items (
    return_item_id SERIAL PRIMARY KEY,
    return_id INTEGER NOT NULL REFERENCES refunds(return_id) ON DELETE CASCADE,
    order_item_id INTEGER NOT NULL REFERENCES order_items(order_item_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    refund_amount NUMERIC(10,2) CHECK (refund_amount >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(return_id, order_item_id)
);

CREATE TABLE IF NOT EXISTS wishlists (
    wishlist_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, product_id)
);

CREATE TABLE IF NOT EXISTS reviews (
    review_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(customer_id) ON DELETE SET NULL,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(customer_id, product_id)
);

CREATE TABLE IF NOT EXISTS system_logs (
    log_id BIGSERIAL PRIMARY KEY,
    source VARCHAR(100),
    event_type VARCHAR(100),
    level VARCHAR(20) CHECK (level IN ('INFO','WARN','ERROR','CRITICAL')) DEFAULT 'INFO',
    payload JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO categories (category_name) VALUES
('Футболки'), ('Джинси'), ('Сукні'), ('Взуття'), ('Аксесуари')
ON CONFLICT (category_name) DO NOTHING;

INSERT INTO customers (first_name, last_name, email, phone, password_hash) VALUES
('Іван', 'Петренко', 'ivan@example.com', '+380501234567', 'hash1'),
('Марія', 'Коваленко', 'maria@example.com', '+380671234568', 'hash2'),
('Олександр', 'Шевченко', 'olexandr@example.com', '+380931234569', 'hash3'),
('Наталія', 'Бойко', 'natalia@example.com', '+380631234570', 'hash4'),
('Андрій', 'Мельник', 'andriy@example.com', '+380991234571', 'hash5')
ON CONFLICT (email) DO NOTHING;

INSERT INTO products (name, description, base_price, category_id) VALUES
('Футболка Basic Cotton', 'Зручна бавовняна футболка', 350.00, 1),
('Джинси Slim Fit', 'Стильні джинси slim fit', 1200.00, 2),
('Сукня літня кльош', 'Легка літня сукня', 850.00, 3),
('Кросівки спортивні', 'Зручні кросівки', 1500.00, 4),
('Сонцезахороні окуляри', 'Стильні окуляри', 450.00, 5)
ON CONFLICT (name) DO NOTHING;

INSERT INTO product_inventory (product_id, size, color, quantity_in_stock, sku) VALUES
(1, 'S', 'Білий', 25, 'TSHIRT-S-WHITE'), (1, 'M', 'Білий', 30, 'TSHIRT-M-WHITE'),
(1, 'L', 'Чорний', 20, 'TSHIRT-L-BLACK'), (2, 'M', 'Синій', 15, 'JEANS-M-BLUE'),
(2, 'L', 'Синій', 12, 'JEANS-L-BLUE'), (3, 'S', 'Рожевий', 8, 'DRESS-S-PINK'),
(3, 'M', 'Блакитний', 10, 'DRESS-M-BLUE'), (4, '42', 'Чорний', 20, 'SHOES-42-BLACK'),
(4, '43', 'Білий', 18, 'SHOES-43-WHITE'), (5, 'Універсальний', 'Чорний', 50, 'GLASSES-BLACK')
ON CONFLICT (sku) DO NOTHING;

INSERT INTO orders (customer_id, invoice_total, order_status, payment_required) VALUES
(1, 350.00, 'delivered', TRUE), (2, 2050.00, 'shipped', TRUE),
(3, 850.00, 'processing', TRUE), (1, 1200.00, 'confirmed', FALSE),
(4, 450.00, 'pending', TRUE);

INSERT INTO order_items (order_id, inventory_id, quantity, unit_price) VALUES
(1, 1, 1, 350.00), (2, 4, 1, 1200.00), (2, 8, 1, 1500.00),
(3, 6, 1, 850.00), (4, 5, 1, 1200.00), (5, 10, 1, 450.00)
ON CONFLICT (order_id, inventory_id) DO NOTHING;

INSERT INTO payments (order_id, customer_id, amount_paid, payment_method, payment_status, transaction_id) VALUES
(1, 1, 350.00, 'card', 'completed', 'TXN001'),
(2, 2, 2050.00, 'paypal', 'completed', 'TXN002'),
(3, 3, 850.00, 'bank_transfer', 'completed', 'TXN003')
ON CONFLICT (transaction_id) DO NOTHING;

INSERT INTO payments (order_id, customer_id, amount_paid, payment_method, payment_status, transaction_id)
SELECT 5, 4, 450.00, 'card', 'pending', NULL
WHERE NOT EXISTS (
    SELECT 1 FROM payments WHERE order_id = 5 AND transaction_id IS NULL
);

INSERT INTO wishlists (customer_id, product_id) VALUES
(1, 3), (1, 5), (2, 1), (3, 4), (4, 2)
ON CONFLICT (customer_id, product_id) DO NOTHING;

INSERT INTO reviews (customer_id, product_id, rating, comment_text) VALUES
(1, 1, 4, 'Якісна футболка, але дала усідку'),
(2, 2, 5, 'Чудові джинси, дуже зручні'),
(3, 3, 5, 'Супер сукня!'),
(1, 4, 3, 'Кросівки непогані, але підошва зносилась'),
(4, 5, 4, 'Стильні окуляри')
ON CONFLICT (customer_id, product_id) DO NOTHING;

SELECT 'categories' as table_name, COUNT(*) as row_count FROM categories
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_inventory', COUNT(*) FROM product_inventory
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'wishlists', COUNT(*) FROM wishlists
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
ORDER BY table_name;

SELECT
    c.category_name,
    COUNT(p.product_id) AS number_of_products
FROM categories c
JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_name
ORDER BY number_of_products DESC;

SELECT
    c.first_name || ' ' || c.last_name AS customer_name,
    SUM(o.invoice_total) AS total_spent,
    AVG(o.invoice_total) AS average_order_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_spent DESC;

SELECT
    c.category_name,
    MIN(p.base_price) AS min_price,
    MAX(p.base_price) AS max_price
FROM categories c
JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_name;

SELECT
    p.name AS product_name,
    SUM(pi.quantity_in_stock) AS total_stock
FROM products p
JOIN product_inventory pi ON p.product_id = pi.product_id
GROUP BY p.name
HAVING SUM(pi.quantity_in_stock) > 0
ORDER BY total_stock ASC;

SELECT
    c.first_name,
    c.last_name,
    o.order_id,
    p.amount_paid
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_status = 'completed';

SELECT
    p.name,
    AVG(r.rating) AS average_rating
FROM products p
LEFT JOIN reviews r ON p.product_id = r.product_id
GROUP BY p.name
ORDER BY average_rating DESC NULLS LAST;

SELECT
    c.first_name,
    r.rating,
    r.comment_text
FROM customers c
RIGHT JOIN reviews r ON c.customer_id = r.customer_id;

SELECT
    p.name,
    w.customer_id AS wished_by_customer,
    r.customer_id AS reviewed_by_customer,
    r.rating
FROM wishlists w
FULL JOIN reviews r ON w.product_id = r.product_id
JOIN products p ON p.product_id = COALESCE(w.product_id, r.product_id);

SELECT
    customer_id,
    first_name,
    last_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM orders
    WHERE invoice_total > (SELECT AVG(invoice_total) FROM orders)
);

SELECT
    p.name,
    p.base_price,
    (SELECT AVG(p2.base_price)
     FROM products p2
     WHERE p2.category_id = p.category_id) AS avg_price_in_category
FROM products p;

SELECT
    c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN reviews r ON p.product_id = r.product_id
GROUP BY c.category_name
HAVING AVG(r.rating) > (
    SELECT AVG(rating) FROM reviews
);
