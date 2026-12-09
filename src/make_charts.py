"""Build the Substack charts from the project's own SQL files.

Each chart runs a query from sql/ so the picture always matches the numbers
in the query file. Output: reports/figures/*.png
"""
from pathlib import Path

import duckdb
import matplotlib.pyplot as plt

REPO_ROOT = Path(__file__).resolve().parent.parent
PROCESSED = REPO_ROOT / "data" / "processed"
CUSTOM = REPO_ROOT / "data" / "custom"
SQL = REPO_ROOT / "sql"
FIGURES = REPO_ROOT / "reports" / "figures"

WOUESSI = "#2600A3"
SHADE_1 = "#7259C3"
SHADE_2 = "#9D8CD6"
SHADE_3 = "#B3A6DF"

TEXT, TEXT_2, GRID = "#191919", "#666666", "#e6e6e6"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 11,
    "axes.edgecolor": GRID,
    "axes.labelcolor": TEXT_2,
    "xtick.color": TEXT_2,
    "ytick.color": TEXT_2,
    "axes.spines.top": False,
    "axes.spines.right": False,
})


def connect():
    con = duckdb.connect()
    files = (sorted(PROCESSED.glob("*.csv")) + sorted(PROCESSED.glob("*.parquet"))
             + sorted(CUSTOM.glob("*.csv")))
    for f in files:
        reader = "read_parquet" if f.suffix == ".parquet" else "read_csv_auto"
        con.execute(f"CREATE VIEW {f.stem} AS SELECT * FROM {reader}('{f}')")
    return con


def run(con, name):
    return con.execute((SQL / name).read_text()).df()


def finish(fig, ax, title, subtitle, source, filename):
    fig.text(0.01, 0.965, title, fontsize=15, fontweight="bold", color=TEXT, va="top")
    fig.text(0.01, 0.905, subtitle, fontsize=11, color=TEXT_2, va="top")
    fig.text(0.01, 0.01, source, fontsize=8.5, color=TEXT_2)
    fig.tight_layout(rect=(0, 0.04, 1, 0.86))
    fig.savefig(FIGURES / filename, dpi=200, facecolor="white")
    plt.close(fig)


def chart_adoption_by_size(con):
    df = run(con, "03_ai_use_by_size.sql")
    order = ["1 to 4 employees", "5 to 19 employees", "20 to 99 employees", "100 or more employees"]
    colors = dict(zip(order, [SHADE_3, SHADE_2, SHADE_1, WOUESSI]))
    years = [2024, 2025, 2026]
    fig, ax = plt.subplots(figsize=(8, 5))
    for size in order:
        row = df[df["employee_size"] == size].iloc[0]
        vals = [row["pct_2024"], row["pct_2025"], row["pct_2026"]]
        ax.plot(years, vals, color=colors[size], linewidth=2, marker="o", markersize=8,
                markeredgecolor="white", markeredgewidth=2)
        ax.annotate(f"{size.replace(' employees', '')}: {vals[-1]:.1f}%", (2026, vals[-1]),
                    xytext=(10, 0), textcoords="offset points", va="center", color=TEXT, fontsize=10)
    ax.set_xticks(years, ["Q2 2024", "Q2 2025", "Q2 2026"])
    ax.set_xlim(2023.85, 2026.9)
    ax.set_ylim(0, 32)
    ax.set_ylabel("% of businesses using AI")
    ax.grid(axis="y", color=GRID, linewidth=1)
    ax.set_axisbelow(True)
    finish(fig, ax, "Small firms are falling behind on AI",
           "Share of Canadian businesses that used AI in the previous 12 months, by employees",
           "Source: Statistics Canada, Canadian Survey on Business Conditions (tables 33-10-0825, 1004, 1167). Query 03.",
           "01_ai_use_by_size.png")


def chart_ai_types(con):
    df = run(con, "07_ai_types_2026.sql").head(8).iloc[::-1].copy()
    labels = df["ai_type"].astype(str).map(lambda s: s[:1].upper() + s[1:] if s else s)
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.barh(labels, df["pct_of_ai_users"], color=WOUESSI, height=0.6)
    for y, v in enumerate(df["pct_of_ai_users"]):
        ax.text(v + 0.6, y, f"{v:.1f}%", va="center", color=TEXT, fontsize=10)
    ax.set_xlim(0, 42)
    ax.set_xlabel("% of businesses that use AI")
    ax.tick_params(axis="y", length=0)
    ax.grid(axis="x", color=GRID, linewidth=1)
    ax.set_axisbelow(True)
    finish(fig, ax, "What AI users actually use it for",
           "Top 8 AI applications among Canadian businesses using AI, Q2 2026",
           "Source: Statistics Canada, table 33-10-1167-01. Shares of AI users (inferred base). Query 07.",
           "02_ai_types_2026.png")


def chart_supplier_size(con):
    df = run(con, "28_supplier_size_share.sql")
    labels = [s.replace(" or more", "+") for s in df["supplier_size"]]
    y = range(len(df))
    fig, ax = plt.subplots(figsize=(8, 5))
    h = 0.36
    ax.barh([i + h / 2 + 0.01 for i in y], df["all_pct"], height=h, color=SHADE_2, label="All PSPC contracts")
    ax.barh([i - h / 2 - 0.01 for i in y], df["digital_services_pct"], height=h, color=WOUESSI,
            label="Digital services contracts")
    for i, (a, d) in enumerate(zip(df["all_pct"], df["digital_services_pct"])):
        ax.text(a + 0.6, i + h / 2 + 0.01, f"{a:.1f}%", va="center", fontsize=9.5, color=TEXT)
        ax.text(d + 0.6, i - h / 2 - 0.01, f"{d:.1f}%", va="center", fontsize=9.5, color=TEXT)
    ax.set_yticks(list(y), [f"{l} employees" for l in labels])
    ax.invert_yaxis()
    ax.set_xlim(0, 52)
    ax.set_xlabel("% of contracts won")
    ax.tick_params(axis="y", length=0)
    ax.grid(axis="x", color=GRID, linewidth=1)
    ax.set_axisbelow(True)
    handles, labels_ = ax.get_legend_handles_labels()
    ax.legend(handles[::-1], labels_[::-1], frameon=False, loc="upper right")
    finish(fig, ax, "Large firms win most federal digital work",
           "Share of PSPC contracts by supplier size, FY2024-25 to FY2026-27",
           "Source: CanadaBuys contract history (PSPC). One row per contract; size unknown for a third, excluded. Query 28.",
           "03_supplier_size.png")


def chart_scenarios(con):
    df = run(con, "32_proposal_savings_scenarios.sql")
    fig, ax = plt.subplots(figsize=(8, 4.5))
    names = [s.capitalize() for s in df["scenario"]]
    vals = df["extra_profit_per_year_cad"] + df["net_cost_savings_cad"]
    ax.bar(names, vals, color=WOUESSI, width=0.5)
    for i, v in enumerate(vals):
        label = f"-${abs(v):,.0f}" if v < 0 else f"${v:,.0f}"
        ax.text(i, max(v, 0) + max(vals) * 0.02, label, ha="center", color=TEXT, fontsize=11)
    ax.set_ylabel("CAD per year")
    ax.yaxis.set_major_formatter(lambda v, _: f"${v/1000:,.0f}K")
    ax.grid(axis="y", color=GRID, linewidth=1)
    ax.set_axisbelow(True)
    ax.tick_params(axis="x", length=0)
    finish(fig, ax, "What AI-assisted proposals could be worth",
           "Net time savings plus expected extra profit per year, three sourced scenarios",
           "Model: query 32. Inputs from CanadaBuys, Statistics Canada, Job Bank, Loopio, Dell'Acqua et al. 2023, Noy and Zhang 2023.",
           "04_proposal_scenarios.png")


if __name__ == "__main__":
    FIGURES.mkdir(parents=True, exist_ok=True)
    con = connect()
    chart_adoption_by_size(con)
    chart_ai_types(con)
    chart_supplier_size(con)
    chart_scenarios(con)
    print("Charts saved to", FIGURES)
