-- 05 - Uma avaliação por pedido

-- Passo 1: ver a numeração funcionando
SELECT
    order_id,
    review_score,
    review_answer_timestamp,
    ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY review_answer_timestamp DESC
    ) AS ordem
FROM raw_order_reviews
WHERE order_id = 'df56136b8031ecd28e200bb18e6ddb2e';

CREATE OR REPLACE TABLE reviews_unicas AS
SELECT *
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC
        ) AS ordem
    FROM raw_order_reviews
)
WHERE ordem = 1;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos
FROM reviews_unicas;