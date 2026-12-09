# Entrega e Satisfação do Cliente: E-commerce Olist

Análise de **dados reais** de ~100 mil pedidos de um marketplace brasileiro (Olist, 2016 a 2018) para responder: **atrasos na entrega derrubam a satisfação do cliente?** Pipeline completo: modelagem e carga no PostgreSQL, consultas SQL com CTEs e funções de janela, e conferência dos resultados com pandas e gráficos com matplotlib.

## Perguntas de negócio

1. Qual a proporção de pedidos entregues com atraso e como isso afeta a nota do cliente?
2. Quais estados têm mais atrasos?
3. Como evoluiu a receita mensal e quais categorias mais vendem?

## Principais resultados

- **96.470 pedidos entregues**; **6,8%** chegaram depois da data prometida. Nota média geral: **4,14**.
- A nota despenca com o atraso:

| Situação da entrega | Pedidos | Nota média | Notas 1 ou 2 |
| --- | ---: | ---: | ---: |
| No prazo ou antes | 89.936 | 4,28 | 9,5% |
| Atraso de 1 a 3 dias | 1.870 | 3,28 | 32,5% |
| Atraso de 4 a 7 dias | 1.802 | 2,09 | 68,0% |
| Atraso acima de 7 dias | 2.862 | 1,69 | 79,4% |

- **Maranhão (17,4%)**, **Ceará (13,8%)** e **Bahia (12,2%)** têm as maiores taxas de atraso (estados com ao menos 500 pedidos). O Rio de Janeiro também aparece com 12,1%, mesmo sendo um dos maiores mercados.
- A receita cresceu forte em 2017, com pico em **nov/2017 (R$ 987,6 mil, Black Friday)** e estabilidade em torno de R$ 850 a 980 mil por mês em 2018.
- **health_beauty**, **watches_gifts** e **bed_bath_table** lideram em receita. O cartão de crédito concentra a maior parte do valor pago (média de 3,5 parcelas).

![Nota média por situação da entrega](imagens/nota_por_atraso.png)
![Estados com maior taxa de atraso](imagens/atraso_por_estado.png)
![Receita mensal](imagens/receita_mensal.png)

> Os resultados mostram **associação**, não prova de causa: pedidos atrasados também podem ter outros problemas (produto errado, avariado) que influenciam a nota.

## Tecnologias

PostgreSQL 16 · SQL (CTEs, window functions, FILTER, views) · Python (pandas, matplotlib)

## Estrutura

| Arquivo | Descrição |
| --- | --- |
| `sql/01_schema.sql` | Criação das tabelas com chaves e restrições |
| `sql/00_carregar_dados.sql` | Carga dos CSVs com `\copy` |
| `sql/02_vw_entregas.sql` | View base: um registro por pedido entregue, com dias de atraso e nota |
| `sql/03_consultas.sql` | As 6 consultas de análise |
| `analise.py` | Reproduz os números com pandas e gera os gráficos |
| `dados/LEIAME.md` | Como baixar os dados |

## Como executar

1. Baixe os CSVs conforme `dados/LEIAME.md`.
2. No `psql`, na raiz do projeto, em um banco vazio:

```sql
\i sql/01_schema.sql
\i sql/00_carregar_dados.sql
\i sql/02_vw_entregas.sql
\i sql/03_consultas.sql
```

3. Para os gráficos:

```bash
pip install -r requirements.txt
python analise.py
```

## Decisões técnicas

- **Nota por pedido:** algumas compras têm mais de uma avaliação; a nota é agregada por pedido antes do `JOIN` para não duplicar pedidos nem inflar receitas.
- **Atraso:** diferença em dias entre a entrega ao cliente e a data estimada, calculada com `::date` para ignorar horário.
- **Receita mensal:** só meses completos (jan/2017 a ago/2018); os demais têm poucos pedidos.
- **Chaves:** `review_id` repete no dataset original, por isso `order_reviews` não tem chave primária.
- **Conferência:** os números do SQL foram conferidos com um cálculo independente em pandas (`analise.py`), com resultados idênticos.

## Fonte dos dados

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Dados reais e anonimizados, licença CC BY-NC-SA 4.0. Projeto para fins de estudo e portfólio, sem uso comercial.

## Autor

Felipe Vieira Dal Poz, estudante de Análise e Desenvolvimento de Sistemas (Fatec Presidente Prudente).
