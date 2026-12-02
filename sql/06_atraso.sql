-- 06 - Atraso de cada pedido entregue
CREATE OR REPLACE TABLE pedidos_entregues AS
SELECT
    order_id,
    customer_id,
    order_purchase_timestamp,
    order_estimated_delivery_date,
    order_delivered_customer_date,
    date_diff(
        'day',
        order_estimated_delivery_date,
        order_delivered_customer_date
    ) AS dias_atraso
FROM raw_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

SELECT COUNT(*) AS pedidos
FROM pedidos_entregues;

SELECT COUNT(*) AS pedidos
FROM pedidos_entregues
WHERE dias_atraso > 0;