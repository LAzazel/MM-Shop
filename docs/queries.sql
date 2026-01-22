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