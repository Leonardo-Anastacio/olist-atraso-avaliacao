SELECT
    order_id,
    COUNT(*) AS avaliacoes
FROM raw_order_reviews
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY avaliacoes DESC
LIMIT 10;

 SELECT
    order_id,
    review_score,
    review_creation_date,
    review_answer_timestamp
FROM raw_order_reviews
WHERE order_id = 'df56136b8031ecd28e200bb18e6ddb2e'
ORDER BY review_creation_date;

-- Decisão: manter uma avaliação por pedido,
-- usando o review_answer_timestamp mais recente.   