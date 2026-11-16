"""Reshapes results/*.csv into one tidy table, results/dashboard_data.csv, for Tableau or Power BI.

One row per number: view, row, measure, value. Load the file, filter on `view`, put `row` on one axis,
`value` on the other and `measure` on colour.

Usage:  python build_dashboard_data.py
"""
import csv
import pathlib

HERE = pathlib.Path(__file__).parent
R = HERE / "results"

# For each summary table: the columns that name a row. Every other numeric column becomes a measure.
KEYS = {
    "02_monthly_revenue": ["month_label"],
    "03_revenue_concentration": ["pct_of_customers"],
    "04_customer_tiers": ["tier"],
    "05_new_vs_returning": ["month_label"],
    "06_cohort_retention": ["cohort_label", "months_later"],
    "07_countries": ["country"],
    "08_order_frequency": ["order_frequency"],
    "09_breadth": ["dimension", "item"],
    "10_option_sizing": ["option", "customer_group"],
}

rows = []
for path in sorted(R.glob("[0-9]*.csv")):
    keys = KEYS.get(path.stem)
    if keys is None:
        continue
    with path.open(encoding="utf-8") as f:
        for order, r in enumerate(csv.DictReader(f), 1):
            label = " | ".join(r[k] for k in keys)
            for col, val in r.items():
                if col in keys or col.endswith("_order") or val == "":
                    continue
                try:
                    float(val)
                except ValueError:
                    continue
                rows.append([path.stem, label, order, col, val])

out = R / "dashboard_data.csv"
with out.open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["view", "row", "row_order", "measure", "value"])
    w.writerows(rows)
print(f"wrote {out} with {len(rows)} rows")
