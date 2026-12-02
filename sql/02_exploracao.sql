DESCRIBE raw_orders;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos
FROM raw_orders;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos
FROM raw_order_items;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos
FROM raw_order_reviews;

SELECT order_status,
    COUNT(*) AS pedidos
FROM raw_orders
GROUP BY order_status
ORDER BY pedidos DESC;
