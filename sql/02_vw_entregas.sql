-- View base: um registro por pedido entregue, com atraso, nota média e valores.
-- dias_atraso > 0 significa entrega depois da data prometida ao cliente.
-- A nota é agregada por pedido antes do JOIN para não duplicar pedidos com mais de uma avaliação.
CREATE OR REPLACE VIEW vw_entregas AS
WITH itens AS (
    SELECT order_id,
           SUM(price)         AS valor_produtos,
           SUM(freight_value) AS valor_frete
    FROM order_items
    GROUP BY order_id
),
notas AS (
    SELECT order_id, AVG(review_score) AS nota
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_state                                   AS estado,
    o.order_purchase_timestamp::date                   AS data_compra,
    DATE_TRUNC('month', o.order_purchase_timestamp)::date AS mes_compra,
    o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date AS dias_atraso,
    (o.order_delivered_customer_date::date > o.order_estimated_delivery_date::date) AS atrasou,
    o.order_delivered_customer_date::date - o.order_purchase_timestamp::date      AS dias_ate_entrega,
    i.valor_produtos,
    i.valor_frete,
    n.nota
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN itens i     ON i.order_id = o.order_id
LEFT JOIN notas n ON n.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
