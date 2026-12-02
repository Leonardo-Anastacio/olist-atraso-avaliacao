# Atraso na entrega × avaliação do cliente | Olist

**Só 6,8% dos pedidos chegam atrasados, mas, quando atrasam, a nota média do cliente cai de 4,29 para 2,27.**

Análise de 96 mil pedidos entregues do e-commerce brasileiro Olist (2016–2018), cruzando o atraso em relação à data prometida com a avaliação do cliente. SQL no DuckDB, modelo estrela e painel no Power BI.

No meu dia a dia em operação de NOC, o SLA é o que mostra se estamos dentro do esperado, com que consistência operamos e como as nossas falhas chegam ao cliente. O prazo de entrega prometido pela Olist funciona da mesma forma: é um SLA com o cliente. Por isso, a pergunta deste projeto é direta: o atraso impacta a avaliação? Se sim, quanto, e onde essa falha realmente pesa?

## Principais achados

**1. O atraso derruba a nota pela metade.**
6,77% dos pedidos entregues chegaram depois da data prometida. Esses pedidos têm nota média de **2,27**, contra **4,29** dos entregues no prazo.

**2. A primeira semana de atraso define a nota.**
A nota perde cerca de 1 ponto a cada faixa na primeira semana e depois estabiliza perto de 1,7:

| Faixa de atraso | Nota média | Pedidos |
|---|---:|---:|
| No prazo | 4,29 | 89.936 |
| 1 a 3 dias | 3,29 | 1.870 |
| 4 a 7 dias | 2,10 | 1.802 |
| 8 a 14 dias | 1,67 | 1.478 |
| Mais de 14 dias | 1,72 | 1.384 |

**3. O atraso depende da promessa de prazo, não só da distância.**
Os estados do Norte, os mais distantes, estão entre os que **menos** atrasam: AM (2,8%) e RO (2,9%) recebem prazos prometidos de 40 a 46 dias. O atraso se concentra no Nordeste, com AL (21,4%), MA (17,4%) e SE (15,2%), que recebem prazos intermediários, de cerca de 31 a 33 dias. O RJ chama atenção: prazo próximo ao do Sudeste e 12,1% de atraso, quase três vezes o de SP (4,5%).

**4. O efeito aparece em todas as categorias.**
Nas 22 categorias com pelo menos 50 pedidos atrasados, a nota dos atrasados fica entre 2,09 e 2,43. O que muda a queda é o ponto de partida: categorias com nota alta no prazo, como brinquedos (queda de 2,25), perdem mais; móveis de escritório, que já parte de 3,76, perde menos (1,40).

**Extra: dois picos de atraso no período.** Nov/2017 (cerca de 12%) e fev–mar/2018 (até cerca de 19%), contra um patamar de 3% a 6% no restante. O primeiro coincide com a Black Friday; os dados não permitem confirmar a causa.

---

## Painel

| Página | Pergunta |
|---|---|
| Visão geral | Quanto atrasa e quanto a nota cai? |
| Faixas de atraso | Quando a nota cai? |
| Geografia | Onde o atraso acontece, e por quê? |
| Categorias | O efeito muda conforme o produto? |

![Visão geral](imagens/01_visao_geral.png)
![Faixas de atraso](imagens/02_faixas_atraso.png)
![Geografia](imagens/03_geografia.png)
![Categorias](imagens/04_categorias.png)

---

## Como foi feito

**Ferramentas:** DuckDB (SQL), VS Code e Power BI.

**Dados:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), no Kaggle: 9 tabelas, com pedidos de set/2016 a out/2018.

**Modelo estrela:**

```text
                 dim_calendario (1 linha por dia)
                        │
dim_cliente ──── fato_pedidos ──── ponte_categoria ──── dim_categoria
(1 por cliente)  (1 por pedido)    (pedido × categoria)  (1 por categoria)
```

| Tabela | Grão | Linhas |
|---|---|---:|
| `fato_pedidos` | 1 pedido entregue | 96.470 |
| `dim_cliente` | 1 cliente | 99.441 |
| `dim_calendario` | 1 dia (2016–2018) | 1.096 |
| `dim_categoria` | 1 categoria | 74 |
| `ponte_categoria` | 1 pedido × categoria | 97.268 |

A tabela ponte existe porque 723 pedidos têm produtos de mais de uma categoria. No Power BI, o relacionamento entre a fato e a ponte usa filtro em ambas as direções, para que o filtro de categoria chegue aos pedidos sem contá-los duas vezes.

As medidas em DAX foram validadas contra os resultados do SQL antes da montagem do painel.

---

## Decisões e limitações

**Decisões:**
- **Atraso** = data de entrega ao cliente − data prometida, em dias. Positivo significa atraso.
- **Escopo:** pedidos com status `delivered` e com data de entrega (96.470 de 99.441).
- **Avaliações repetidas:** alguns pedidos têm mais de uma avaliação. Foi mantida a mais recente, pela data de resposta do cliente.
- **Pedidos sem avaliação** (646) ficam na fato: entram no % de atraso, mas não na nota média.
- **Produtos sem categoria** (1.392 linhas da ponte) aparecem como `sem categoria`, em vez de serem descartados.
- **Amostra mínima:** meses e estados com menos de 100 pedidos e categorias com menos de 50 pedidos atrasados ficam fora dos gráficos, para evitar percentuais instáveis.

**Limitações:**
- Os dados mostram **associação**, não causa. Fatores como transportadora ou tipo de produto não estão no dataset.
- Há atrasos extremos, de −147 a +188 dias, que podem ser erros de cadastro. Eles foram mantidos e afetam pouco as médias, mas merecem investigação.
- O dataset é público e anonimizado, e cobre só 2016–2018.

---

## Estrutura do repositório

```text
olist-entregas/
├── sql/
│   ├── 01_carga.sql                 # Carga dos 9 CSVs
│   ├── 02_exploracao.sql            # Grão e qualidade das tabelas
│   ├── 03_joins.sql                 # LEFT × INNER JOIN
│   ├── 04_avaliacoes_repetidas.sql  # Investigação das avaliações duplicadas
│   ├── 05_avaliacao_unica.sql       # Uma avaliação por pedido (ROW_NUMBER)
│   ├── 06_atraso.sql                # Cálculo do atraso
│   ├── 07_atraso_x_avaliacao.sql    # Nota: no prazo × atrasado
│   ├── 08_faixas_atraso.sql         # Nota por faixa de atraso
│   ├── 09_atraso_por_estado.sql     # Atraso e prazo prometido por UF
│   ├── 10_atraso_por_categoria.sql  # Categoria e tabela pedido × categoria
│   ├── 11_modelo_estrela.sql        # Fato, dimensões, ponte e calendário
│   └── 12_exportar_powerbi.sql      # Exportação para Parquet
├── powerbi/
│   └── olist_entregas.pbix
├── imagens/
└── README.md
```

**Para reproduzir:** baixe o dataset do Kaggle, extraia os CSVs em `dados/brutos/`, abra o banco com `duckdb olist.duckdb` e rode os arquivos de `sql/` em ordem, de 01 a 12, com `.read sql/<arquivo>.sql`. Depois, abra o `.pbix` e clique em **Atualizar**.

