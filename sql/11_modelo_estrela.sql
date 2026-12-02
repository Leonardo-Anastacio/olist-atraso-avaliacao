-- 11 - Modelo estrela

-- Fato: 1 linha por pedido entregue
CREATE OR REPLACE TABLE fato_pedidos AS
SELECT
    p.order_id,
    p.customer_id,
    CAST(p.order_purchase_timestamp AS DATE)      AS data_compra,
    CAST(p.order_estimated_delivery_date AS DATE) AS data_prevista,
    CAST(p.order_delivered_customer_date AS DATE) AS data_entrega,
    p.dias_atraso,
    CASE
        WHEN p.dias_atraso <= 0  THEN '0. No prazo'
        WHEN p.dias_atraso <= 3  THEN '1. 1 a 3 dias'
        WHEN p.dias_atraso <= 7  THEN '2. 4 a 7 dias'
        WHEN p.dias_atraso <= 14 THEN '3. 8 a 14 dias'
        ELSE '4. Mais de 14 dias'
    END AS faixa_atraso,
    date_diff('day', p.order_purchase_timestamp, p.order_estimated_delivery_date) AS prazo_prometido,
    r.review_score AS nota
FROM pedidos_entregues AS p
LEFT JOIN reviews_unicas AS r
    ON p.order_id = r.order_id;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos,
    COUNT(*) FILTER (WHERE nota IS NULL) AS sem_nota
FROM fato_pedidos;

-- Dimensão: cliente (1 linha por customer_id)
CREATE OR REPLACE TABLE dim_cliente AS
SELECT
    customer_id,
    customer_city  AS cidade,
    customer_state AS uf,
    CASE
        WHEN customer_state IN ('SP', 'RJ', 'MG', 'ES') THEN 'Sudeste'
        WHEN customer_state IN ('PR','SC','RS') THEN 'Sul'
        WHEN customer_state IN ('MT','MS','GO','DF') THEN 'Centro-Oeste'
        WHEN customer_state IN ('MA','PI','CE','RN','PB','PE','AL','SE','BA') THEN 'Nordeste'
        WHEN customer_state IN ('AC','AM','AP','PA','RO','RR','TO') THEN 'Norte'
            
     END AS regiao
FROM raw_customers;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT customer_id) AS clientes,
    COUNT(*) FILTER (WHERE regiao IS NULL) AS sem_regiao
    FROM dim_cliente;

SELECT
    regiao,
    COUNT(DISTINCT uf) AS ufs,
    string_agg(DISTINCT uf, ', ') AS lista_ufs
FROM dim_cliente
GROUP BY regiao
ORDER BY regiao;

SELECT
MIN(data_compra) AS compra_min,  MAX(data_compra) AS compra_max,
MIN(data_prevista) AS data_prevista_min,  MAX(data_prevista) AS  data_prevista_max,
MIN(data_entrega) AS data_entrega_min,  MAX(data_entrega) AS data_entrega_max,
MIN(dias_atraso) AS dias_atraso_min,  MAX(dias_atraso) AS dias_atraso_max,
MIN(nota) AS nota_min,  MAX(nota) AS nota_max
FROM fato_pedidos;


CREATE OR REPLACE TABLE dim_calendario AS
SELECT
    CAST(dia AS DATE) AS data,
    year(dia)    AS ano,
    quarter(dia) AS trimestre,
    month(dia)   AS mes,
    ['Jan','Fev','Mar','Abr','Mai','Jun',
     'Jul','Ago','Set','Out','Nov','Dez'][month(dia)] AS nome_mes,
    strftime(dia, '%Y-%m') AS ano_mes,
    isodow(dia) AS dia_semana,
    ['Seg','Ter','Qua','Qui','Sex','Sáb','Dom'][isodow(dia)] AS nome_dia
FROM range(DATE '2016-01-01', DATE '2019-01-01', INTERVAL 1 DAY) AS t(dia);

-- Conferência
SELECT
    COUNT(*)  AS linhas,
    MIN(data) AS data_min,
    MAX(data) AS data_max
FROM dim_calendario;

-- Ponte: 1 linha por pedido x categoria
CREATE OR REPLACE TABLE ponte_categoria AS
SELECT order_id, categoria
FROM pedido_categoria;

-- Dimensão: categoria (1 linha por categoria)
CREATE OR REPLACE TABLE dim_categoria AS
SELECT DISTINCT
    pc.categoria,
    replace(pc.categoria, '_', ' ') AS categoria_nome,
    t.product_category_name_english AS categoria_ingles
FROM pedido_categoria AS pc
LEFT JOIN raw_product_category_name_translation AS t
    ON pc.categoria = t.product_category_name;


SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT order_id) AS pedidos
FROM ponte_categoria;

SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT categoria) AS categorias,
    COUNT(*) FILTER (WHERE categoria_ingles IS NULL) AS sem_ingles
FROM dim_categoria;

