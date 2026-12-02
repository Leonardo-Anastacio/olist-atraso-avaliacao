
SELECT
    CASE
        WHEN p.dias_atraso > 0 THEN 'Atrasado'
        ELSE 'No prazo'
    END AS status_entrega,
    COUNT(*) AS pedidos,
   ROUND(AVG(r.review_score), 2) AS nota_media
    FROM pedidos_entregues AS p
INNER JOIN reviews_unicas AS r
    ON p.order_id = r.order_id
GROUP BY status_entrega
ORDER BY status_entrega;