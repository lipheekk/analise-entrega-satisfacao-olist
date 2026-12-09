-- Carga dos CSVs (execute no psql, na raiz do projeto, depois de 01_schema.sql).
-- Os arquivos ficam em dados/ (baixe do Kaggle; veja o README).
\copy customers FROM 'dados/olist_customers_dataset.csv' CSV HEADER
\copy sellers FROM 'dados/olist_sellers_dataset.csv' CSV HEADER
\copy products FROM 'dados/olist_products_dataset.csv' CSV HEADER
\copy product_category_name_translation FROM 'dados/product_category_name_translation.csv' CSV HEADER
\copy orders FROM 'dados/olist_orders_dataset.csv' CSV HEADER
\copy order_items FROM 'dados/olist_order_items_dataset.csv' CSV HEADER
\copy order_payments FROM 'dados/olist_order_payments_dataset.csv' CSV HEADER
\copy order_reviews FROM 'dados/olist_order_reviews_dataset.csv' CSV HEADER

-- Atualiza estatísticas para o planejador de consultas do PostgreSQL.
ANALYZE;
