COPY fato_pedidos    TO 'powerbi/fato_pedidos.parquet'    (FORMAT parquet);
COPY dim_cliente     TO 'powerbi/dim_cliente.parquet'     (FORMAT parquet);
COPY dim_calendario  TO 'powerbi/dim_calendario.parquet'  (FORMAT parquet);
COPY dim_categoria   TO 'powerbi/dim_categoria.parquet'   (FORMAT parquet);
COPY ponte_categoria TO 'powerbi/ponte_categoria.parquet' (FORMAT parquet);

SELECT 'fato_pedidos' AS arquivo, COUNT(*) AS linhas FROM 'powerbi/fato_pedidos.parquet'
UNION ALL SELECT 'dim_cliente',     COUNT(*) FROM 'powerbi/dim_cliente.parquet'
UNION ALL SELECT 'dim_calendario',  COUNT(*) FROM 'powerbi/dim_calendario.parquet'
UNION ALL SELECT 'dim_categoria',   COUNT(*) FROM 'powerbi/dim_categoria.parquet'
UNION ALL SELECT 'ponte_categoria', COUNT(*) FROM 'powerbi/ponte_categoria.parquet';

