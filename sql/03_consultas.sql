-- Consultas de análise: entrega e satisfação do cliente (Olist, 2016-2018).

-- 1) Visão geral dos pedidos entregues
SELECT
    COUNT(*)                                          AS pedidos_entregues,
    ROUND(100.0 * COUNT(*) FILTER (WHERE atrasou) / COUNT(*), 1) AS pct_atrasados,
    ROUND(AVG(dias_ate_entrega), 1)                   AS media_dias_ate_entrega,
    ROUND(AVG(nota), 2)                               AS nota_media
FROM vw_entregas;

-- 2) Nota média por situação da entrega (principal pergunta do projeto)
SELECT
    CASE
        WHEN dias_atraso <= 0 THEN '1. No prazo ou antes'
        WHEN dias_atraso <= 3 THEN '2. Atraso de 1 a 3 dias'
        WHEN dias_atraso <= 7 THEN '3. Atraso de 4 a 7 dias'
        ELSE                       '4. Atraso acima de 7 dias'
    END AS situacao_entrega,
    COUNT(*)                                   AS pedidos,
    ROUND(AVG(nota), 2)                        AS nota_media,
    ROUND(100.0 * COUNT(*) FILTER (WHERE nota <= 2) / COUNT(nota), 1) AS pct_notas_1_ou_2
FROM vw_entregas
WHERE nota IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- 3) Estados com maior taxa de atraso (mínimo de 500 pedidos entregues)
SELECT
    estado,
    COUNT(*)                                                     AS pedidos,
    ROUND(100.0 * COUNT(*) FILTER (WHERE atrasou) / COUNT(*), 1) AS pct_atrasados,
    ROUND(AVG(dias_ate_entrega), 1)                              AS media_dias_ate_entrega,
    ROUND(AVG(nota), 2)                                          AS nota_media
FROM vw_entregas
GROUP BY estado
HAVING COUNT(*) >= 500
ORDER BY pct_atrasados DESC
LIMIT 10;

-- 4) Receita mensal (produtos) e crescimento sobre o mês anterior
WITH mensal AS (
    SELECT mes_compra, COUNT(*) AS pedidos, SUM(valor_produtos) AS receita
    FROM vw_entregas
    WHERE mes_compra BETWEEN DATE '2017-01-01' AND DATE '2018-08-01'  -- meses completos
    GROUP BY mes_compra
)
SELECT
    mes_compra,
    pedidos,
    ROUND(receita, 2) AS receita,
    ROUND(100.0 * (receita - LAG(receita) OVER (ORDER BY mes_compra))
          / LAG(receita) OVER (ORDER BY mes_compra), 1) AS crescimento_pct
FROM mensal
ORDER BY mes_compra;

-- 5) Top 10 categorias por receita, com participação no total
WITH por_categoria AS (
    SELECT
        COALESCE(t.product_category_name_english, 'sem categoria') AS categoria,
        SUM(i.price) AS receita,
        COUNT(DISTINCT i.order_id) AS pedidos
    FROM order_items i
    JOIN orders o   ON o.order_id = i.order_id AND o.order_status = 'delivered'
    JOIN products p ON p.product_id = i.product_id
    LEFT JOIN product_category_name_translation t
           ON t.product_category_name = p.product_category_name
    GROUP BY 1
)
SELECT
    categoria,
    pedidos,
    ROUND(receita, 2) AS receita,
    ROUND(100.0 * receita / SUM(receita) OVER (), 1) AS participacao_pct
FROM por_categoria
ORDER BY receita DESC
LIMIT 10;

-- 6) Formas de pagamento: pedidos, valor total e média de parcelas
SELECT
    payment_type                          AS forma_pagamento,
    COUNT(DISTINCT order_id)              AS pedidos,
    ROUND(SUM(payment_value), 2)          AS valor_total,
    ROUND(AVG(payment_installments), 1)   AS media_parcelas
FROM order_payments
GROUP BY payment_type
ORDER BY valor_total DESC;
