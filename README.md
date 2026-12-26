# NCC Telecoms Analysis (Nigeria, 2015 to Oct 2026)

A portfolio project on real data from the Nigerian Communications Commission (NCC). Built with MySQL (cleaning and analysis), Power BI (dashboard) and a Situation, Complication, Resolution (SCR) report.

**Question:** how has the Nigerian mobile market changed, and what is driving it: market share, number porting, data use, network technology and internet conversion?

## Dashboard

![Power BI dashboard](dashboard/dashboard.png)

## Six investigations

| # | Investigation | Headline finding |
|---|---|---|
| 1 | Operator market share | MTN leads with 52.3% of GSM lines (Oct 2026), up from 37.3% in 2019 |
| 2 | Number porting | Porting explains little of the change in lines: only 17 of 48 operator-year cases move the same way as subscribers, median 0.17% |
| 3 | Data consumption | Data per line grew from 3.8 GB (2023) to 9.9 GB a month (2026); total data use grew 34%, 36%, 40% year on year |
| 4 | Technology, 2G to 5G | 4G is now the largest generation at 54.5% of lines |
| 5 | Broadband vs data use | Broadband subscriptions +42% against data use +250% (Jan 2023 to Oct 2026) |
| 6 | Internet conversion | 2026 share of lines with internet: Airtel 85.2%, MTN 84.6%, Globacom 67.6%, T2 23.1% |

Total GSM lines: 203.0M (Oct 2026), up 23.6M from Dec 2025 (179.4M).

## Repo layout

- `report/` the 11 page SCR report, with appendices (data quality log, result tables, definitions)
- `data/cleaned/` cleaned CSVs: broadband, data usage (TB), generation share, internet by technology, internet by GSM operator
- `data/raw/` the original NCC extracts for the 8 tables used
- `sql/NCC_dataset.sql` cleaning and the six investigations, with findings in the comments
- `dashboard/dashboard.png` Power BI dashboard screenshot

## Data cleaning

| NCC table | Cleaned in |
|---|---|
| 4 Subscribers (GSM) | SQL |
| 14 Porting incoming | SQL |
| 15 Porting outgoing | SQL |
| 7 Generation share | Excel (cleaned file in `data/cleaned/`) |
| 8 Internet by technology | Excel |
| 9 Internet (GSM) | Excel |
| 13 Broadband | Excel |
| 16 Data usage (TB) | Excel |

SQL cleaning steps (in `sql/NCC_dataset.sql`): staged copies of the raw tables, converted periods to dates, and removed Visafone and Vitel (too little data) and the TOTAL rows (totals were recalculated). 2021 porting data is incomplete, so porting analysis starts from late 2021 with caution.

## Method notes

- Lines, subscriptions and shares are stocks: a single month or an average is used, never a sum across months. Porting and data used are flows and are summed.
- Eight of the 18 NCC tables are used (4, 7, 8, 9, 13, 14, 15, 16). The rest were cleaned but are not needed for these questions.
- The data quality log and limitations are in Appendix A and section 4 of the report.

## Tools

MySQL Workbench, Power BI (DAX), Python for report charts.

Author: Onanefe Addison ([@OnanefeTGA](https://x.com/OnanefeTGA))
