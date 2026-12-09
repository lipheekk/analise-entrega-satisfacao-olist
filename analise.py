"""Análise de entrega e satisfação do cliente no e-commerce da Olist (2016-2018).

Lê os CSVs em dados/, repete as principais análises do SQL em pandas (conferência dos
resultados) e salva os gráficos em imagens/.

Uso: python analise.py
"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

DADOS = Path("dados")
IMAGENS = Path("imagens")
IMAGENS.mkdir(exist_ok=True)

COR = "#1f5a8a"
COR_DESTAQUE = "#c0392b"


def carregar_entregas() -> pd.DataFrame:
    """Um registro por pedido entregue, equivalente à view vw_entregas do SQL."""
    pedidos = pd.read_csv(
        DADOS / "olist_orders_dataset.csv",
        parse_dates=[
            "order_purchase_timestamp",
            "order_delivered_customer_date",
            "order_estimated_delivery_date",
        ],
    )
    clientes = pd.read_csv(DADOS / "olist_customers_dataset.csv", usecols=["customer_id", "customer_state"])
    itens = pd.read_csv(DADOS / "olist_order_items_dataset.csv", usecols=["order_id", "price", "freight_value"])
    notas = pd.read_csv(DADOS / "olist_order_reviews_dataset.csv", usecols=["order_id", "review_score"])

    itens = itens.groupby("order_id", as_index=False).agg(
        valor_produtos=("price", "sum"), valor_frete=("freight_value", "sum")
    )
    notas = notas.groupby("order_id", as_index=False).agg(nota=("review_score", "mean"))

    df = (
        pedidos[pedidos.order_status.eq("delivered") & pedidos.order_delivered_customer_date.notna()]
        .merge(clientes, on="customer_id")
        .merge(itens, on="order_id")
        .merge(notas, on="order_id", how="left")
    )
    entrega = df.order_delivered_customer_date.dt.normalize()
    df["dias_atraso"] = (entrega - df.order_estimated_delivery_date.dt.normalize()).dt.days
    df["dias_ate_entrega"] = (entrega - df.order_purchase_timestamp.dt.normalize()).dt.days
    df["atrasou"] = df.dias_atraso > 0
    df["mes_compra"] = df.order_purchase_timestamp.dt.to_period("M").dt.to_timestamp()
    return df


def faixa_atraso(dias: pd.Series) -> pd.Series:
    return pd.cut(
        dias,
        bins=[-10_000, 0, 3, 7, 10_000],
        labels=["No prazo\nou antes", "Atraso\n1 a 3 dias", "Atraso\n4 a 7 dias", "Atraso\n> 7 dias"],
    )


def main() -> None:
    df = carregar_entregas()

    print(f"Pedidos entregues: {len(df):,}")
    print(f"Pedidos atrasados: {df.atrasou.mean() * 100:.1f}%")
    print(f"Média de dias até a entrega: {df.dias_ate_entrega.mean():.1f}")
    print(f"Nota média: {df.nota.mean():.2f}")

    # --- Gráfico 1: nota média por situação da entrega
    com_nota = df.dropna(subset=["nota"]).assign(faixa=lambda d: faixa_atraso(d.dias_atraso))
    por_faixa = com_nota.groupby("faixa", observed=True).agg(
        pedidos=("nota", "size"),
        nota_media=("nota", "mean"),
        pct_1_ou_2=("nota", lambda s: 100 * (s <= 2).mean()),
    )
    print("\nNota por situação da entrega:\n", por_faixa.round(2))

    fig, ax = plt.subplots(figsize=(8, 4.5))
    cores = [COR] + [COR_DESTAQUE] * 3
    barras = ax.bar(por_faixa.index, por_faixa.nota_media, color=cores)
    ax.bar_label(barras, fmt="%.2f", padding=3)
    ax.set_ylim(0, 5)
    ax.set_ylabel("Nota média (1 a 5)")
    ax.set_title("Quanto mais atrasa, menor a nota do cliente")
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(IMAGENS / "nota_por_atraso.png", dpi=150)
    plt.close(fig)

    # --- Gráfico 2: estados com maior taxa de atraso (mínimo de 500 pedidos)
    por_estado = (
        df.groupby("customer_state")
        .agg(pedidos=("order_id", "size"), pct_atrasados=("atrasou", lambda s: 100 * s.mean()))
        .query("pedidos >= 500")
        .sort_values("pct_atrasados", ascending=False)
        .head(10)
    )
    print("\nEstados com mais atraso:\n", por_estado.round(1))

    fig, ax = plt.subplots(figsize=(8, 4.5))
    barras = ax.barh(por_estado.index[::-1], por_estado.pct_atrasados[::-1], color=COR)
    ax.bar_label(barras, fmt="%.1f%%", padding=3)
    ax.set_xlabel("Pedidos entregues com atraso (%)")
    ax.set_title("Os 10 estados com maior taxa de atraso")
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(IMAGENS / "atraso_por_estado.png", dpi=150)
    plt.close(fig)

    # --- Gráfico 3: receita mensal (meses completos)
    mensal = (
        df[(df.mes_compra >= "2017-01-01") & (df.mes_compra <= "2018-08-01")]
        .groupby("mes_compra")
        .valor_produtos.sum()
        / 1000
    )
    fig, ax = plt.subplots(figsize=(8, 4.5))
    ax.plot(mensal.index, mensal.values, color=COR, marker="o")
    ax.set_ylabel("Receita de produtos (R$ mil)")
    ax.set_title("Receita mensal (pedidos entregues)")
    ax.spines[["top", "right"]].set_visible(False)
    fig.autofmt_xdate()
    fig.tight_layout()
    fig.savefig(IMAGENS / "receita_mensal.png", dpi=150)
    plt.close(fig)


if __name__ == "__main__":
    main()
