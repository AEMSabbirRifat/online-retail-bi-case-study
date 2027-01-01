# Forty accounts, 29% of account revenue: a business intelligence story from problem to recommendation

**Live case study:** https://scaleupwithsabbir.github.io/#retail-revenue-concentration

**The question.** A UK online gift retailer had a record November. Who carries that revenue, how fragile is it, and where should the next growth come from?

**The answer in four numbers** (UCI Online Retail, 541,909 invoice lines, 1 December 2010 to 9 December 2011)

| Finding | Value |
|---|---|
| Account revenue that comes from the 40 largest accounts (0.9% of customers) | 29.4% (24.9% of all revenue, 25.7% of account revenue in the November peak) |
| Customers who ordered once in the year | 1,493 (34.6%), bringing 6.5% of account revenue |
| Account revenue from the 1,353 mid-tier accounts (£1,000 to £4,999) | 34.9% |
| Scenario: one more order a year from each mid-tier account | about £649k, the sum of each account's own typical order |

The six-view investigation, what was tried, the three options and the scored recommendation are on the live page.

## How it is built

1. **Data.** One public file, included in `data/`.
2. **SQL.** `sql/00_clean_transactions.sql` builds the analysis tables. Files `01` to `11` each answer one question.
3. **Summary tables.** `run_analysis.py` runs every query with DuckDB and writes `results/*.csv`.
4. **Dashboards.** `build_dashboard_data.py` reshapes the summary tables into one tidy file, `results/dashboard_data.csv`, that loads straight into Tableau or Power BI.
5. **Page.** `build_site_data.py` writes `results/site_data.ts`. The portfolio page reads every number from it, so the page cannot drift from the SQL output.
6. **Tableau workbook.** `tableau/Retail Revenue Check.twbx` rebuilds the main views from the raw invoice lines, independently of the SQL.

```
data/online_retail_part*.csv.gz   the source file as CSV, gzip, in three parts
sql/                         12 SQL files (DuckDB dialect), one per question
results/                     11 summary tables (CSV)
results/dashboard_data.csv   the same numbers as one tidy table for Tableau or Power BI
results/site_data.ts         the same numbers as the page's data file
tableau/                     the packaged Tableau workbook
run_analysis.py              runs the SQL, writes results/
build_dashboard_data.py      writes results/dashboard_data.csv
build_site_data.py           writes results/site_data.ts
```

## Reproduce it

```bash
git clone https://github.com/AEMSabbirRifat/online-retail-bi-case-study.git
cd online-retail-bi-case-study
pip install duckdb
python run_analysis.py
python build_dashboard_data.py
python build_site_data.py
```

No model and no AI step: the analysis is SQL from start to finish.

## Data source and licence

- Source: Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33, https://archive.ics.uci.edu/dataset/352/online+retail
- Licence: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The file may be shared and adapted with attribution.
- `data/online_retail_part1.csv.gz` to `part3` are a CSV copy of the dataset with its original eight columns and all 541,909 rows, split into three files only to keep each one small. UCI distributes the same data as one Excel file.
- Changes made in the analysis: aggregation into counts, sums, shares and medians.
- The retailer is not named in the source. This is independent work, not affiliated with or endorsed by the retailer, UCI or the dataset's author.

## Privacy

The source file identifies customers only by the retailer's own account number, with no names or addresses. The analysis uses that number to group invoice lines and writes no account number to any result. Countries with one or two accounts are grouped.

## Definitions and limits

- **Revenue:** quantity times unit price on product lines, net of cancellations, in pounds sterling, rounded to the penny per line. Postage, fees, manual adjustments and bad-debt lines are left out.
- **Orders** in the monthly table are invoices with at least one line sold at a price above zero. Zero-price stock entries are not orders.
- **Products** are counted by stock code, ignoring upper and lower case.
- **Duplicates:** the file holds 5,268 exact duplicate rows. They are kept, because the source does not say whether they are errors. Without them the 40 largest accounts bring 29.5% instead of 29.4%.
- **Customer views** use the 84.6% of revenue tied to a customer account. Accounts whose only activity was a cancelled order are left out.
- **Home market:** an account that ships to more than one country is assigned to the country with most of its invoice lines.
- **Markets** are the source's own country labels, which include "European Community". Goods were shipped to 36 markets outside the UK; 35 of them have a customer account.
- **New and returning:** December 2010 is the first month in the file, so new and existing customers cannot be told apart there. December 2011 covers nine days.
- **Option sizes** are scenarios at rates observed in the file, not forecasts. The file has no cost or margin data, so everything is revenue, not profit.
- "What was tried" describes what is visible in the data (a wide catalogue and many export markets), not management's stated intent.

Independent analysis by Sabbir Rifat.
