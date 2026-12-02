SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT p.order_id) AS pedidos
FROM pedidos_entregues AS p
INNER JOIN raw_order_items AS i
    ON p.order_id = i.order_id
INNER JOIN raw_products AS pr 
ON i.product_id = pr.product_id;

SELECT 
 COUNT(*) AS linhas,
 COUNT(DISTINCT product_id) AS produtos
 FROM raw_products;

 SELECT
    i.order_id,
    COUNT(DISTINCT pr.product_category_name) AS Categorias
FROM pedidos_entregues AS p
INNER JOIN raw_order_items AS i
    ON p.order_id = i.order_id
INNER JOIN raw_products AS pr 
ON i.product_id = pr.product_id
GROUP BY i.order_id
HAVING COUNT (DISTINCT pr.product_category_name) >1
LIMIT 10;

SELECT COUNT(*) AS pedidos_multicategoria
FROM (
    SELECT
    i.order_id,
    COUNT(DISTINCT pr.product_category_name) AS Categorias
FROM pedidos_entregues AS p
INNER JOIN raw_order_items AS i
    ON p.order_id = i.order_id
INNER JOIN raw_products AS pr 
ON i.product_id = pr.product_id
GROUP BY i.order_id
HAVING COUNT (DISTINCT pr.product_category_name) >1
);

-- Passo 4: pares únicos de pedido x categoria (opção B)
CREATE OR REPLACE TABLE pedido_categoria AS
SELECT DISTINCT
    i.order_id,
   COALESCE(pr.product_category_name, 'sem_categoria') AS categoria
FROM pedidos_entregues AS p
INNER JOIN raw_order_items AS i
    ON p.order_id = i.order_id
INNER JOIN raw_products AS pr
    ON i.product_id = pr.product_id;


SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos,
    COUNT(*) FILTER (WHERE categoria = 'sem_categoria') AS sem_categoria
FROM pedido_categoria;


-- Passo 5: queda da nota com o atraso, por categoria
SELECT
    pc.categoria,
    COUNT(*) AS pedidos,
    COUNT(*) FILTER (WHERE p.dias_atraso > 0) AS atrasados,
    ROUND(AVG(r.review_score) FILTER (WHERE p.dias_atraso <= 0), 2) AS nota_no_prazo,
    ROUND(AVG(r.review_score) FILTER (WHERE p.dias_atraso > 0), 2) AS nota_atrasado,
   ROUND(AVG(r.review_score) FILTER (WHERE p.dias_atraso <= 0) - AVG(r.review_score) FILTER (WHERE p.dias_atraso > 0), 2) AS queda 
FROM pedido_categoria AS pc
INNER JOIN pedidos_entregues AS p
    ON pc.order_id = p.order_id
INNER JOIN reviews_unicas AS r
    ON pc.order_id = r.order_id
GROUP BY pc.categoria
HAVING COUNT(*) FILTER (WHERE p.dias_atraso > 0) >= 50
ORDER BY queda DESC;

-- Achado: o atraso pesa em todas as categorias, com queda de 1,4 a 2,25 pontos. A categoria muda pouco o resultado; o atraso em si é o fator principal.--