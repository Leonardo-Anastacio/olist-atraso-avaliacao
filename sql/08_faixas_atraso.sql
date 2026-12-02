SELECT
    CASE
        WHEN p.dias_atraso <= 0 THEN '0. No prazo'
        WHEN p.dias_atraso <= 3 THEN '1. 1 a 3 dias'
        WHEN p.dias_atraso <= 7 THEN '2. 4 a 7 dias'
        WHEN p.dias_atraso <= 14 THEN '3. 8 a 14 dias'
        WHEN p.dias_atraso > 14 THEN '4. Mais de 14 dias' 
    END AS faixa_atraso,
    COUNT(*) AS pedidos,
    ROUND(AVG(r.review_score), 2) AS nota_media
FROM pedidos_entregues AS p
INNER JOIN reviews_unicas AS r
    ON p.order_id = r.order_id
GROUP BY faixa_atraso
ORDER BY faixa_atraso;

-- Achado: A primeira semana é decisiva, temos quedas bruscas nas notas médias e depois uma pequena variação com mais tempo de atraso.--