# NYC 311 Response-Time and Backlog Analysis (2024)

**How fast does New York City respond to 3.4 million service requests, and where do the long waits come from?**

I analysed a full year of NYC 311 service requests (January to December 2024) with **Python, MySQL, Excel and Power BI**. The work shows which agencies are fast, which are slow, where requests are still stuck open, what drives a slow response, and what the city could change.

---

## Business question

The city receives complaints about noise, heating, trees, taxis and more. Each one is handled by a different agency. This project answers:

1. How long does each agency take to close a request (the typical time, not only the average)?
2. Which complaint types and boroughs have the most slow requests?
3. Does speed change by month, borough, or the way people contact the city (phone, online, mobile)?
4. Where is the backlog, and what should the city do first?
5. Which details of a request predict that it will take more than 7 days?

## Dataset

- **Source:** [NYC Open Data, "311 Service Requests from 2010 to Present"](https://data.cityofnewyork.us/) (dataset ID `erm2-nwe9`)
- **Period:** 1 January 2024 to 31 December 2024
- **Size:** 3,457,597 requests, downloaded month by month as 12 CSV files (13 columns each)
- **Columns used:** request ID, created date, closed date, agency, complaint type, descriptor, location type, ZIP, borough, status, resolution text, contact channel

## Tools and skills

| Tool | What I used it for |
|---|---|
| **Python** (pandas, numpy, matplotlib, scikit-learn, Jupyter) | Loading 12 files, data-quality audit, cleaning, cross-checking my MySQL numbers, charts, a gradient-boosting model that predicts requests taking over 7 days |
| **MySQL 8** | Loading 3.46M rows, indexes, views, CTEs, window functions (`RANK`, `ROW_NUMBER`, `LAG`, running totals), medians, summary tables |
| **Excel** | Power Query to load a summary table, PivotTables with slicers, calculated fields, `XLOOKUP`, `UNIQUE`, `FILTER`, `SORTBY`, `SUMIFS`, an executive summary sheet with a combo chart |
| **Power BI** | 5-page dashboard: star schema, DAX measures, conditional formatting, decomposition tree, page navigation |

## How I did it

1. **Loaded 3.46M rows** into MySQL from 12 monthly CSV files and added indexes for speed.
2. **Audited data quality** in Python and MySQL (missing closing dates, impossible dates, midnight-only timestamps, missing boroughs, invalid ZIP codes).
3. **Built a clean "slim" table** of 3,392,721 usable requests (valid closing time), with the response time in hours. **Python and MySQL give the same row counts**, which I used as a cross-check.
4. **Calculated medians** per agency with window functions, because averages are pulled up by a few extremely slow requests.
5. **Wrote advanced SQL** (`sql/05_advanced_queries.sql`): top complaint types per agency (`RANK`), slowest types per agency (`ROW_NUMBER`), agency slow rate against the city rate (CTE), month-over-month change (`LAG`), and a running total.
6. **Trained a model** (gradient boosting) on 300,000 sampled requests to find which details predict a wait of over 7 days.
7. **Built an Excel workbook** from a 6,984-row summary table (Excel stops at 1,048,576 rows, so the full data cannot be loaded).
8. **Built the Power BI dashboard** with a star schema (`dim_agency` connected to the fact and summary tables) and DAX measures.

## Key findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **Police respond fastest.** | NYPD: 1.5M requests (44.8% of all), median **1.1 hours**, 99.1% closed within 24 hours. |
| 2 | **Four agencies take two weeks or more for a typical request.** | Median hours: TLC 1,736 (about 72 days), EDC 841, DPR 621, DOB 372. |
| 3 | **Housing is the biggest source of slow requests.** | HPD is 21% of all requests; 36.7% took over 7 days. HPD accounts for about **43%** of the roughly 630,000 slow requests (268,235). |
| 4 | **Some agencies are slow almost every time.** | Share of requests over 7 days: EDC 97.3%, TLC 81.1%, DPR 64.3%, DOB 58.1% (city overall 18.6%). |
| 5 | **"Unsanitary Condition" is the single largest slow complaint.** | About 71,000 requests took over 7 days (58.8% of that type). |
| 6 | **Backlog is concentrated.** | **53% of DHS requests** (27,553 of 51,990) and 9.6% of DPR requests have no closing date. |
| 7 | **Summer is slower.** | July and August: 20.5% and 21.2% took over 7 days, versus 16.4% in September and 16.2% in October. |
| 8 | **Borough gaps are smaller than complaint-type gaps.** | Manhattan 22.1% vs Queens 15.5% over 7 days. Complaint types range from under 1% to over 99%. |
| 9 | **Mobile requests close fastest, but the channel is not the cause.** | Closed within 24 hours: mobile 84.7%, online 62.0%, phone 46.9%. In the model, contact channel adds almost nothing once the complaint type is known. |
| 10 | **Agency and complaint type predict slow requests.** | Gradient-boosting model: AUC 0.95, accuracy 89.1% against an 81.5% baseline, precision 70.1%, recall 71.9%. Borough, channel, hour and weekday add very little. |

## Recommendations

1. **Prioritise HPD's top five complaint types** (about 192K slow requests) with inspection capacity and a clear response target.
2. **Review the DHS and DPR backlogs.** More than half of DHS requests have no closing date.
3. **Look first at agencies and complaint types, not at contact channels.** Mobile and online requests close faster, but the model shows the channel adds little once the complaint type is known, so more mobile reporting alone is unlikely to fix delays.
4. **Report queue-type services separately** (for example tree requests and for-hire vehicle complaints), so they do not hide real delays in the headline numbers.

## Dashboard (5 pages)

**Page 1: Overview**
![Overview](images/1_overview.png)

**Page 2: Agency scorecard**
![Agencies](images/2_agencies.png)

**Page 3: Complaint deep-dive** (decomposition tree and heat map)
![Complaints](images/3_complaints.png)

**Page 4: Backlog and channels**
![Backlog](images/4_backlog.png)

**Page 5: What drives slow requests** (model results and slowest complaint types)
![Drivers](images/5_drivers.png)

## Python analysis

![Monthly](images/py_01_monthly.png)
![Agencies and complaints](images/py_02_agencies_complaints.png)
![Feature importance](images/py_03_feature_importance.png)

## Excel workbook

`excel/NYC311_Analysis.xlsx` has a `Data` sheet (Power Query), two PivotTables with slicers, a scorecard built with `XLOOKUP` and dynamic-array formulas, and an executive summary.

![Excel executive summary](images/excel_executive_summary.png)

## Data quality and limitations

- **"Closed" means the agency closed the ticket**, not that the problem was fixed.
- **64,876 requests (1.9%) are excluded** from response-time figures because they are still open, have no closing date, or have impossible dates. This includes 988 requests closed before they were created and 27,563 marked "Closed" with no closing date.
- **Open requests are not in the averages.** For agencies with a large backlog (such as DHS), the speed figures describe only the closed part, so the real wait is likely longer.
- **Agencies handle different kinds of work**, so comparing agencies directly is not perfectly fair. That is why I also analyse complaint types.
- **Some "slow" services are queues by design** (for example new tree requests). I treat them separately.
- **Channel results are an association, not proof**, because channels carry different complaint mixes. 7.7% of requests have an unknown channel.
- **Small differences between tools.** Python counts 629,941 requests over 7 days (18.6%), MySQL 629,873 (the stored hours are rounded to 2 decimals), and the older dashboard summary tables 628,769 (18.5%). I have not traced the exact cause of the last difference. It is about 0.2%.
- **The model finds associations, not causes**, and I tested it on a random split of the year, not on future months.
- **Page 5 feature-importance values** were typed into Power BI from the notebook output and are accurate to about 0.002.
- **Page 5 table** covers the 30 most common complaint types; rarer ones are grouped as "Other" and not shown.
- Some agencies record only the date, not the time (180 DOHMH requests in January were created at exactly midnight).
- I did not publish the report to the Power BI Service. The dashboard is shared as screenshots, a PDF and the `.pbix` file.

## Repository structure

```
NYC311-Response-Time-Analysis/
  README.md
  images/             dashboard, Python and Excel screenshots
  power bi/           Power BI file (.pbix) and PDF export
  sql/                MySQL scripts 01 to 05, in the order I ran them
  notebooks/          Jupyter notebooks (analysis, Excel export)
  excel/              Excel workbook
  data/summary_tables/   small summary CSVs used by the dashboard
```

## How to reproduce

1. Download the 12 monthly files from NYC Open Data (filter on `created_date` for each month of 2024, and select the 13 columns listed above). Put them in a folder named `data_raw`.
2. Run the scripts in `sql/` in order to build the database, the clean table, the analysis and the summary tables.
3. Open `notebooks/01_nyc311_python_analysis.ipynb` and run all cells. It reads `data_raw` and writes cleaned files to `data_clean`.
4. Run `notebooks/02_export_for_excel.ipynb`, then open `excel/NYC311_Analysis.xlsx` and refresh the Power Query connection.
5. Open the `.pbix` file in Power BI Desktop.

The raw monthly files are about 1.2 GB, so they are not stored in this repository.

## About me

**S.Zohara**, B.Tech CSE graduate (2026) and Data Analyst Intern. I build SQL, Python, Excel and Power BI projects that turn data into clear business recommendations.

- LinkedIn: [linkedin.com/in/shaik-zohara-25995231b](https://www.linkedin.com/in/shaik-zohara-25995231b/)
- GitHub: [github.com/zoharashaik](https://github.com/zoharashaik)
- Email: shaikzohara000@gmail.com
