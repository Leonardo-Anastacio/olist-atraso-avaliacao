-- 09 - Atraso e nota por estado do cliente
SELECT
    c.customer_state AS uf,
    COUNT(*) AS pedidos,
    ROUND(100.0 * COUNT(*) FILTER (WHERE p.dias_atraso > 0) / COUNT(*), 1) AS pct_atraso,
    ROUND(AVG(r.review_score), 2) AS nota_media,
    ROUND(AVG(date_diff('day', p.order_purchase_timestamp, p.order_estimated_delivery_date)), 1) AS prazo_prometido
FROM pedidos_entregues AS p    
INNER JOIN reviews_unicas AS r
    ON p.order_id = r.order_id
INNER JOIN raw_customers AS c
    ON p.customer_id = c.customer_id
GROUP BY uf
ORDER BY pct_atraso DESC;