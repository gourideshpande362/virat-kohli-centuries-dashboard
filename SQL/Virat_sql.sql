-- Virat Kohli – International Centuries Analysis 

CREATE DATABASE IF NOT EXISTS Virat;
USE Virat;
SET SQL_SAFE_UPDATES = 0;


SELECT * FROM cricket;
SELECT COUNT(*) AS total_rows FROM cricket;   --  71

-- 1. DATA CLEANING

-- Rename columns to clearer names
ALTER TABLE cricket RENAME COLUMN Against TO Country;
ALTER TABLE cricket RENAME COLUMN `H/A`   TO Home_Away;
ALTER TABLE cricket RENAME COLUMN Column1 TO Place;

-- Strike Rate: blank values should be NULL, not empty text,
-- so that AVG() ignores them instead of treating them as 0
UPDATE cricket SET `Strike Rate` = NULL WHERE `Strike Rate` = '';

-- Convert Strike Rate to a numeric type
ALTER TABLE cricket MODIFY `Strike Rate` DECIMAL(6,2);

-- Check for missing values
SELECT
    SUM(Score IS NULL)         AS missing_score,
    SUM(`Strike Rate` IS NULL) AS missing_strike_rate,
    SUM(Country IS NULL)       AS missing_country
FROM cricket;

-- 2. BASIC QUERIES

-- Show specific columns
SELECT `Date`, Country, Score, Format, Result FROM cricket;

-- Scores above 200
SELECT * FROM cricket WHERE Score > 200 ORDER BY Score DESC;

-- Matches against Australia
SELECT * FROM cricket WHERE Country = 'Australia';

-- Not-out hundreds
SELECT * FROM cricket WHERE `Out/Not Out` = 'Not Out';

-- Test centuries
SELECT * FROM cricket WHERE Format = 'Test';

-- Man of the Match
SELECT * FROM cricket WHERE `Man of the Match` = 'Yes';

-- Centuries as captain
SELECT COUNT(*) AS captain_centuries FROM cricket WHERE Captain = 'Yes';

-- Home matches
SELECT * FROM cricket WHERE Home_Away = 'Home';

-- All records sorted by score (highest first)
SELECT * FROM cricket ORDER BY Score DESC;

-- Top 10 highest scores
SELECT `Date`, Country, Format, Place, Score, Result
FROM cricket
ORDER BY Score DESC
LIMIT 10;

-- 3. KPIs 

ALTER TABLE cricket ADD COLUMN Result_Clean VARCHAR(20);

UPDATE cricket
SET Result_Clean = CASE
    WHEN Result LIKE 'Won%'  THEN 'Won'
    WHEN Result LIKE 'Lost%' THEN 'Lost'
    ELSE Result
END;

SELECT
    COUNT(*)                                          AS total_centuries,       -- 71
    SUM(Score)                                        AS total_runs,            -- 9,382
    MAX(Score)                                        AS highest_score,         -- 254
    ROUND(AVG(Score), 1)                              AS avg_century_score,     -- 132.1
    SUM(Score >= 150)                                 AS scores_150_plus,       -- 14
    SUM(`Out/Not Out` = 'Not Out')                    AS not_out_hundreds,      -- 20
    SUM(`Man of the Match` = 'Yes')                   AS man_of_the_match,      -- 38
    ROUND(SUM(Result_Clean = 'Won') * 100.0 / COUNT(*), 0) AS team_won_pct  -- 69
FROM cricket;

SELECT Result, COUNT(*) AS matches
FROM cricket
GROUP BY Result;

-- 4. AGGREGATION (GROUP BY / HAVING)

-- Centuries and runs by format
SELECT Format,
       COUNT(*)              AS centuries,
       SUM(Score)            AS total_runs,
       ROUND(AVG(Score), 1)  AS avg_score,
       MAX(Score)            AS highest
FROM cricket
GROUP BY Format
ORDER BY centuries DESC;

-- Centuries and runs by opponent
SELECT Country,
       COUNT(*)              AS centuries,
       SUM(Score)            AS total_runs,
       ROUND(AVG(Score), 1)  AS avg_score
FROM cricket
GROUP BY Country
ORDER BY centuries DESC;

-- Opponents against whom he scored 8 or more centuries
SELECT Country, COUNT(*) AS centuries
FROM cricket
GROUP BY Country
HAVING COUNT(*) >= 8
ORDER BY centuries DESC;

-- Home vs Away
SELECT Home_Away,
       COUNT(*)                                         AS centuries,
       SUM(Score)                                       AS total_runs,
       ROUND(AVG(Score), 1)                             AS avg_score,
       ROUND(SUM(Result_Clean = 'Won') * 100.0 / COUNT(*), 0) AS team_won_pct
FROM cricket
GROUP BY Home_Away;

-- Captain vs not captain
SELECT Captain,
       COUNT(*)                                         AS centuries,
       ROUND(AVG(Score), 1)                             AS avg_score,
       ROUND(SUM(Result_Clean = 'Won') * 100.0 / COUNT(*), 0) AS team_won_pct
FROM cricket
GROUP BY Captain;

-- Team result when he scored a century
SELECT Result_Clean,
       COUNT(*)                                          AS matches,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 0) AS share_pct
FROM cricket
GROUP BY Result_Clean
ORDER BY matches DESC;

-- Top 6 places by centuries
SELECT Place, COUNT(*) AS centuries, SUM(Score) AS total_runs
FROM cricket
GROUP BY Place
ORDER BY centuries DESC, total_runs DESC
LIMIT 6;

-- 5. DATE ANALYSIS

SELECT `Date`, STR_TO_DATE(`Date`, '%d-%m-%Y') AS converted
FROM cricket
WHERE STR_TO_DATE(`Date`, '%d-%m-%Y') IS NULL;

UPDATE cricket SET `Date` = STR_TO_DATE(TRIM(`Date`), '%d-%m-%Y');
ALTER TABLE cricket MODIFY `Date` DATE;

-- Centuries and runs by year
SELECT YEAR(`Date`)  AS year,
       COUNT(*)      AS centuries,
       SUM(Score)    AS total_runs
FROM cricket
GROUP BY YEAR(`Date`)
ORDER BY year;

-- Year with the most centuries
SELECT YEAR(`Date`) AS year, COUNT(*) AS centuries
FROM cricket
GROUP BY YEAR(`Date`)
ORDER BY centuries DESC
LIMIT 1;

-- 6. CASE WHEN

-- Score bands
SELECT
    CASE
        WHEN Score >= 200 THEN '200+'
        WHEN Score >= 150 THEN '150-199'
        ELSE '100-149'
    END AS score_band,
    COUNT(*) AS centuries,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 0) AS share_pct
FROM cricket
GROUP BY score_band
ORDER BY MIN(Score);

-- Strike rate category
SELECT
    CASE
        WHEN `Strike Rate` >= 100 THEN 'Fast (100+)'
        WHEN `Strike Rate` >= 80  THEN 'Moderate (80-99)'
        ELSE 'Slow (below 80)'
    END AS pace,
    COUNT(*) AS centuries
FROM cricket
WHERE `Strike Rate` IS NOT NULL
GROUP BY pace;

-- 7. SUBQUERIES AND CTEs

-- Centuries scored above his average century score
SELECT `Date`, Country, Format, Score
FROM cricket
WHERE Score > (SELECT AVG(Score) FROM cricket)
ORDER BY Score DESC;

-- Top 3 opponents by total runs (CTE)
WITH opp_runs AS (
    SELECT Country, SUM(Score) AS total_runs
    FROM cricket
    GROUP BY Country
)
SELECT *
FROM opp_runs
ORDER BY total_runs DESC
LIMIT 3;

-- 8. WINDOW FUNCTIONS

-- Rank of each century within its format
SELECT `Date`, Format, Country, Score,
       RANK() OVER (PARTITION BY Format ORDER BY Score DESC) AS rank_in_format
FROM cricket;

-- Top 3 scores in each format
WITH ranked AS (
    SELECT `Date`, Format, Country, Score,
           ROW_NUMBER() OVER (PARTITION BY Format ORDER BY Score DESC) AS rn
    FROM cricket
)
SELECT Format, `Date`, Country, Score
FROM ranked
WHERE rn <= 3
ORDER BY Format, Score DESC;

-- Running total of centuries by year
WITH yearly AS (
    SELECT YEAR(`Date`) AS year, COUNT(*) AS centuries
    FROM cricket
    GROUP BY YEAR(`Date`)
)
SELECT year,
       centuries,
       SUM(centuries) OVER (ORDER BY year) AS cumulative_centuries
FROM yearly;

-- Year-over-year change in centuries
WITH yearly AS (
    SELECT YEAR(`Date`) AS year, COUNT(*) AS centuries
    FROM cricket
    GROUP BY YEAR(`Date`)
)
SELECT year,
       centuries,
       centuries - LAG(centuries) OVER (ORDER BY year) AS change_from_prev_year
FROM yearly;

-- 9. BUSINESS-STYLE INSIGHT QUESTIONS
-- Which format gives the team the best win rate when he scores a century?
SELECT Format,
       COUNT(*) AS centuries,
       ROUND(SUM(Result_Clean = 'Won') * 100.0 / COUNT(*), 0) AS team_won_pct
FROM cricket
GROUP BY Format
ORDER BY team_won_pct DESC;

-- Matches where he scored a century but the team lost
SELECT `Date`, Country, Format, Score, Place
FROM cricket
WHERE Result_Clean = 'Lost'
ORDER BY Score DESC;

-- Not-out centuries by format
SELECT Format, COUNT(*) AS not_out_hundreds
FROM cricket
WHERE `Out/Not Out` = 'Not Out'
GROUP BY Format;