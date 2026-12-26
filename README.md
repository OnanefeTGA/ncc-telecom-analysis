# Nigerian Telecoms Market & Usage Analysis (Excel, MySQL + Power BI)

**Analytical question:** Who is winning Nigeria's mobile market, what is driving the growth in data use, and are the networks keeping up? Real NCC (Nigerian Communications Commission) industry statistics, May 2014 to October 2026.

## Situation
Four operators serve the market: MTN, Airtel, Globacom and T2. In October 2026 they reported **203.0 million lines** (MTN 52.3%, Airtel 33.9%, Globacom 12.0%, T2 1.8%). That month Nigerians used 1.81 million terabytes of data, against 0.52 million in January 2023. 54.5% of lines were on 4G and the NCC counted 130.2 million broadband subscriptions.

## Complication
Several headline numbers mislead when read alone:
- **Share shifts are not all customer moves.** MTN's share rose from 38.8% to 51.4% in 2024 while its own lines fell (87.0M to 84.6M). Globacom (61.6M to 20.1M) and T2 (13.9M to 3.3M) reported far fewer lines.
- **Demand and lines are moving apart.** From 2023 to 2025 internet subscriptions fell about 11% while average monthly data use rose about 82%.
- **Broadband is lagging demand.** Subscriptions grew about 42% from January 2023 to October 2026; data use grew about 250%.

## Approach
1. **Cleaning (Excel and MySQL):** tables 7, 8, 9, 13 and 16 were cleaned in Excel; tables 4, 14 and 15 were staged and cleaned in MySQL (periods converted to dates, Visafone, Vitel and TOTAL rows removed, totals rebuilt from the operators).
2. **Data quality log:** nine checks run before analysis, each with how it was handled (Appendix A of the report).
3. **Six investigations (MySQL):** aggregation and window functions (`LAG`, `LEAD`, `RANK`, `SUM() OVER`).
4. **Dashboard (Power BI):** KPI cards, market share, data use growth, generation share, broadband vs data use and a porting matrix.
5. **Report:** a Situation, Complication, Resolution (SCR) write-up with appendices.

Lines, subscriptions and shares are stocks, read at year-end or averaged, never summed across months. Porting and data used are flows and are summed.

## Key findings
| # | Question | Finding |
|---|---|---|
| 1 | Who gained or lost market share? | MTN leads every year. Its share rose from 37.3% (end 2019) to **52.3%** (Oct 2026), but the 2024 jump came from other operators' reported losses |
| 2 | Does porting explain subscriber change? | **No.** It moved the same way as subscribers in only 17 of 48 operator-years, and then explained a median of **0.17%** of the change |
| 3 | How fast has data use grown? | **34%, 36% and 40%** a year, driven by use per line (3.8 to **9.9 GB** a month), not by more lines |
| 4 | How fast are users moving to 4G and 5G? | Since May 2023: 4G +29.5 points, 5G +5.1, 2G -22.1, 3G -12.4. **4G (54.5%)** passed 2G in July 2024; the pace has slowed since |
| 5 | Is broadband keeping pace? | **No.** Subscriptions +42% against data use +250% |
| 6 | Which operator converts lines into internet users best? | MTN led in 8 of 13 years, but **Airtel (85.2%)** edges MTN (84.6%) in 2026. Globacom 67.6%, T2 23.1% |

## Recommendations
- **Plan for capacity, not connections.** Use is growing 34% to 40% a year on a flat-to-falling base of lines, so the pressure comes from heavier use per line.
- **Do not build a growth story on porting.** It explains well under 1% of the typical change. Activations and disconnections, which would explain it, are not in the public data.
- **Target 2G.** 36.2% of lines are still on 2G, and the move to 4G has slowed.
- **Track broadband growth against demand.** Subscription growth (3%, 12%, 16%) is accelerating but still well behind use growth.
- **Next steps:** ask the NCC why Globacom's and T2's reported lines fell in 2024, and add network quality and state-level data.

## Dashboard
![NCC telecommunications dashboard](NCC%20Dashboard.png)

## Limitations
- Figures are lines or subscriptions, not people. Usage is industry-wide, so per-line figures are averages and cannot be split by operator.
- Porting covers only numbers that were ported. Activations, disconnections and migrations are not in the data.
- Some periods are partial: lines start in May 2014, network generations in May 2023, and 2026 ends in October. 2021 porting data is incomplete.
- Several large movements (Globacom in May 2024, the generation-share steps) may be reporting changes. Their cause is unconfirmed.
- The findings show association, not cause.

## Files
| File | What it is |
|---|---|
| [NCC_dataset.sql](NCC_dataset.sql) | Cleaning and the six investigations (MySQL), with findings in the comments |
| [Nigerian Telecoms SCR Report.docx](Nigerian%20Telecoms%20SCR%20Report.docx) | Written report: situation, complication, resolution, with data quality log and result tables |
| [NCC Dashboard.png](NCC%20Dashboard.png) | Power BI dashboard screenshot |
| [data/cleaned](data/cleaned) | Cleaned CSVs for tables 7, 8, 9, 13 and 16 (cleaned in Excel) |
| [data/raw](data/raw) | Original NCC extracts for the 8 tables used (tables 4, 14 and 15 were cleaned in SQL) |

## Tools
Excel · MySQL · Power BI · Microsoft Word
