# Virat Kohli – International Centuries Analysis (SQL)

SQL analysis of Virat Kohli's 71 international centuries (2009–2022), including data cleaning and queries on formats, opponents, years, venues and match results.

## Files
- `virat_kohli_project.sql` – all queries, from cleaning to advanced analysis

## Dataset
One row per century, with columns for date, opponent, format, score, strike rate, venue, home/away, captain, Man of the Match, out/not out and match result.

## Data Cleaning
- Renamed columns for clarity (`Against` → `Country`, `H/A` → `Home_Away`)
- Converted `Date` from text (`dd-mm-yyyy`) to a proper `DATE` type using `STR_TO_DATE`
- Converted blank Strike Rate values to `NULL` and changed the column to a numeric type
- Standardised Duckworth-Lewis results (`Won (D/L)`, `Lost (D/L)`) into `Won` and `Lost`, which fixed the team win % from 68% to 69%

## Analysis Covered
- **Basic:** filtering, sorting, top 10 scores, home matches, captain and Man of the Match records
- **KPIs:** total centuries, runs, highest score, average score, not-outs, win %
- **Aggregation:** by format, opponent, year, home/away, captain and venue (`GROUP BY`, `HAVING`)
- **CASE WHEN:** score bands and strike rate categories
- **Subqueries and CTEs:** scores above average, top opponents
- **Window functions:** `RANK`, `ROW_NUMBER`, running total, `LAG`

## Validation
Query results were checked against the Power BI/Excel dashboard:

| Metric | Result |
|--------|--------|
| Total centuries | 71 |
| Total runs | 9,382 |
| Highest score | 254 |
| Average century score | 132.1 |
| Scores of 150+ | 14 |
| Not-out hundreds | 20 |
| Man of the Match | 38 |
| Team won % | 69% |

## Key Findings
- 43 centuries came in ODIs and 27 in Tests
- Most centuries came against Australia (15), Sri Lanka (13) and West Indies (11)
- 2017 and 2018 were his best years, with 11 centuries each
- The team won 69% of matches in which he scored a century

## How to Run
1. Create a database and import the data into a table named `cricket`
2. Open `virat_kohli_project.sql` in MySQL Workbench (MySQL 8.0+ needed for window functions)
3. Run the cleaning section first, then the analysis queries

## Tools
MySQL, MySQL Workbench
