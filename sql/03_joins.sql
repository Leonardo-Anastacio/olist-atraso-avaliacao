SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT o.order_id) AS pedidos
FROM raw_orders AS o
LEFT JOIN raw_order_reviews AS r
ON o.order_id = r.order_id;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT o.order_id) AS pedidos
FROM raw_orders AS o
INNER JOIN raw_order_reviews AS r
ON o.order_id = r.order_id;