SELECT *
FROM 04_subscribers_gsm;

SELECT 
	series,
    COUNT(period) total_periods
FROM 04_subscribers_gsm
GROUP BY series;

CREATE TABLE `subscribers_gsm` (
  `period` text,
  `series` text,
  `value` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO subscribers_gsm
SELECT *
FROM 04_subscribers_gsm;

SELECT *
FROM subscribers_gsm;
-- Table successfully staged

DELETE 
FROM subscribers_gsm
WHERE series IN ('TOTAL','visafone');
-- Deleted visafone due to incomplete data affecting the totals and overall calculation 
-- Deleted total due to the change of variables in the set

SELECT *
FROM subscribers_gsm;

UPDATE subscribers_gsm
SET period = STR_TO_DATE(CONCAT(period,'-01'), '%Y-%m-%d');

SELECT *
FROM subscribers_gsm;

-- Investigating market share value
WITH share_value AS(
SELECT 
    series,
    ROUND(AVG(value),0) total_value
FROM subscribers_gsm
GROUP BY series
ORDER BY total_value DESC
)
SELECT *, ROUND(total_value * 100.0/SUM(total_value) OVER(),2) percent_share
FROM share_value;
-- Overall market share


WITH share_value AS(
SELECT 
    YEAR(period) year,
    series,
    ROUND(AVG(value),0) total_value
FROM subscribers_gsm
GROUP BY series, year
),
percent_share AS(
SELECT *, ROUND(total_value * 100.0/SUM(total_value) OVER(PARTITION BY year),2) percent_share
FROM share_value
-- YOY market share
)
SELECT *, RANK() OVER(PARTITION BY year ORDER BY percent_share DESC) ranking
FROM percent_share;
-- MTN ranked first every year
-- T2 was the lowest 
-- Globacom and Airtel were close for second place until 2023
-- Airtel increased significantly above Globacom in 2024 (cause unknown)





-- Investigating the reason for the subscriber count/value 
-- Reason 1: Increased signups
-- Reason 2: Migrating from one network operator to another
-- Reason 3: Deactivations of subscriptions

-- Based on the provided data, porting in and out tables aids with the answering of the question

SELECT series, COUNT(period) total_periods
FROM 14_porting_incoming
GROUP BY series; 
-- Removing VITEL: too much insufficient data
-- Removing TOTAL recalculating new totals


SELECT *
FROM 14_porting_incoming 
WHERE series LIKE 'T2';
-- Globacom missing month 1 to 9 in 2021
-- MTN missing month 1 to 5 and 7 in 2021
-- Airtel missiong month 1 to 5 in 2021, likewise T2

CREATE TABLE `porting_incoming` (
  `period` text,
  `series` text,
  `value` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO porting_incoming
SELECT *
FROM 14_porting_incoming;

UPDATE porting_incoming
SET period = STR_TO_DATE(CONCAT(period,'-01'), '%Y-%m-%d');

DELETE
FROM porting_incoming
WHERE series IN ('VITEL', 'TOTAL');

SELECT *
FROM porting_incoming;



SELECT series, COUNT(period)
FROM 15_porting_outgoing
GROUP BY series; 
-- Removing VITEL: too much insufficient data
-- Removing TOTAL recalculating new totals

SELECT *
FROM 15_porting_outgoing
WHERE series LIKE 'MTN';
-- MTN missing data in 7th month of 2021

CREATE TABLE `porting_outgoing` (
  `period` text,
  `series` text,
  `value` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO porting_outgoing
SELECT *
FROM 15_porting_outgoing;

UPDATE porting_outgoing
SET period = STR_TO_DATE(CONCAT(period,'-01'), '%Y-%m-%d');

DELETE
FROM porting_outgoing
WHERE series IN ('VITEL', 'TOTAL');

SELECT *
FROM porting_outgoing;


-- Flagging 2021 as a year with incomplete data (data was not provided)
-- Beginning analysis of 2021 from Q4 of 2021 (as an effect of caution)

-- Investigating the reason for the subscriber count/value 
-- Reason 1: Increased signups
-- Reason 2: Migrating from one network operator to another
-- Reason 3: Deactivations of subscriptions

-- Based on the provided data, porting in and out tables aids with the answering of the question
WITH ports AS(
SELECT 
	YEAR(pi.period) period,
    pi.series,
    SUM(pi.value - po.value) port_value
FROM porting_incoming pi
LEFT JOIN porting_outgoing po
	ON po.series = pi.series
    AND po.period = pi.period
WHERE pi.period >= '2014-01-01'
GROUP BY YEAR(pi.period), pi.series
),
subscribers AS(
SELECT 
	YEAR(period) period,
    series,
    CASE WHEN MONTH(period) = 12 THEN value
    WHEN DATE(period) = '2026-10-01' THEN value
    ELSE NULL END value
FROM subscribers_gsm sg
),
calculation AS(
SELECT 
	p.period,
    p.series,
    p.port_value,
    MAX(s.value) value
FROM ports p
LEFT JOIN subscribers s
	ON p.period = s.period
    AND p.series = s.series
GROUP BY p.period, p.series, p.port_value
),
Final AS(
SELECT 
	period,
    series,
    port_value,
    value - LAG(value) OVER(PARTITION BY series ORDER BY period) value_change,
    ROUND(port_value/(value - LAG(value) OVER(PARTITION BY series ORDER BY period)) *100.0,2) change_percent,
    CASE WHEN value - LAG(value) OVER(PARTITION BY series ORDER BY period) IS NULL THEN NULL
    WHEN SIGN(port_value) = SIGN(value - LAG(value) OVER(PARTITION BY series ORDER BY period)) THEN 'Yes'
    ELSE 'No'
    END same_direction
FROM calculation
ORDER BY period
)
SELECT 
    same_direction,
    COUNT(*) number
FROM final
GROUP BY same_direction
;
-- After the investigation, it was confirmed that porting was not a primary contributor to the subsciber line change
-- Having 17 out of 48 instead of 52 because 4 were null as they had no previous years, i.e 2014) times did porting and subscriber change correlate
-- A 35% of correlation, Not supported
-- Also, in addition, the median of the 35% was 0.17% - average was 4.1% due to T2 having an outlier of 54.25% 





-- Investigating to see if data usage has increased (as I do not have the activation and deactivation tables)
-- Tables 16 and 9 have been cleaned in Excel

ALTER TABLE internet_gsm 
MODIFY period DATE;

ALTER TABLE data_usage_tb
MODIFY period DATE;

ALTER TABLE internet_by_technology
MODIFY period DATE;



SELECT *
FROM internet_gsm;

SELECT 
	YEAR(period) period,
	SUM(value * 1000.0) total_Gigabytes
FROM data_usage_tb
GROUP BY YEAR(period);


WITH data_calculation AS(
SELECT 
	YEAR(ibt.period) period,
    COUNT(ibt.period) number_of_months,
    ROUND(AVG(ibt.value),0) number_of_avg_subscriber_lines,
    SUM(du.value * 1000.0) total_Gigabytes_per_year,
    ROUND(SUM(du.value * 1000.0)/ROUND(AVG(ibt.value),0),2) yearly_data_per_sub_line
FROM internet_by_technology ibt
LEFT JOIN data_usage_tb du
	ON ibt.period = du.period
WHERE ibt.series = 'TOTAL' 
AND YEAR(ibt.period) >= 2023
GROUP BY YEAR(period)
),
Calculation AS(
SELECT 
	period,
    ROUND(yearly_data_per_sub_line/number_of_months,2) gb_per_line_per_month,
    number_of_avg_subscriber_lines,
    ROUND(total_gigabytes_per_year/number_of_months,2) total_monthly_gb_spend,
    total_Gigabytes_per_year,
    ROUND((ROUND(ROUND(yearly_data_per_sub_line/number_of_months,2)/
		LEAD(ROUND(yearly_data_per_sub_line/number_of_months,2)) OVER(ORDER BY period DESC),2) - 1)
			* 100.0,2) GB_increment_percentage_per_year,
    ROUND(ROUND(number_of_avg_subscriber_lines - LAG(number_of_avg_subscriber_lines) OVER(ORDER BY period),2)
		/LAG(number_of_avg_subscriber_lines) OVER(ORDER BY period) * 100.0,2) yearly_sub_growth,
	yearly_data_per_sub_line,
    number_of_months
FROM data_calculation
),
final AS(
SELECT
	period,
    number_of_months,
    number_of_avg_subscriber_lines avg_sub_lines,
    gb_per_line_per_month monthly_gb_per_line,
    total_monthly_gb_spend monthly_gb_usage,
    ROUND(((total_Gigabytes_per_year/number_of_months)-LAG(total_Gigabytes_per_year/number_of_months)OVER(ORDER BY period))
		/LAG(total_Gigabytes_per_year/number_of_months)OVER(ORDER BY period) * 100.0,2) monthly_usage_growth,
    yearly_data_per_sub_line yearly_gb_per_line,
	total_Gigabytes_per_year yearly_usage_growth,
    GB_increment_percentage_per_year yearly_total_usage,
	yearly_sub_growth sub_growth_percentage
FROM calculation
)
SELECT 
	period,
    sub_growth_percentage,
    monthly_gb_per_line,
    monthly_usage_growth monthly_growth_percent,
    yearly_gb_per_line,
    yearly_total_usage yearly_growth_percent
FROM final
ORDER BY period DESC
;
-- Data usage has been increasing yearly due to the increase in data bought (used) by existing subscribers
-- Not necessarily because subscribers increased (exluding in 2026, both subscribers and data usage increased)
-- 2026 has 10 months instead 12 (due to the time of analysing)





-- Investing the advancing of technology of subscribers (from 2G to 5G)
-- To check if the increase of data was caused because customers moving from lower generatin to higher generation 
-- 		hence causing subscribers to use more data
-- Using table 7, generation share
-- Cleaned in excel

SELECT *
FROM generation_share;

ALTER TABLE generation_share
MODIFY period DATE;

SELECT 
	series,
	MAX(CASE WHEN period = '2026-10-01'THEN value ELSE NULL END) Current_value,
    MAX(CASE WHEN period = '2023-05-01'THEN value ELSE NULL END) start_value,
	ROUND(MAX(CASE WHEN period = '2026-10-01'THEN value ELSE NULL END) 
		- MAX(CASE WHEN period = '2023-05-01'THEN value ELSE NULL END),2) pp_change
 FROM generation_share
 GROUP BY series
 ORDER BY pp_change DESC;
 -- Within the past four years:
 -- 4G has grown it's share of lines from 25.06 to 54.51
 -- Although 2G is still widely used, it has been noted to be the fastest dropping generation
 -- Losing over 20 percentage points
 -- Making 4G the most dominant network now
 

 
 WITH findings AS(
 SELECT 
    period,
    YEAR(period) years,
    series,
    (CASE WHEN period = '2023-05-01' OR period LIKE '%-12-01' OR period = '2026-10-01' THEN value ELSE NULL END) year_end_share
FROM generation_share
WHERE (CASE WHEN period = '2023-05-01' OR period LIKE '%-12-01' OR period = '2026-10-01' THEN value ELSE NULL END) IS NOT NULL
), 
calculation AS(
SELECT 
	years,
    series,
    year_end_share,
    ROUND(year_end_share - LAG(year_end_share) OVER(PARTITION BY series ORDER BY period),2) difference, 
	ROUND((year_end_share - LAG(year_end_share) OVER(PARTITION BY series ORDER BY period))
		/LAG(year_end_share) OVER(PARTITION BY series ORDER BY period) * 100.0,2) difference_percent_points
FROM findings
ORDER BY years, series 
)
SELECT *
FROM calculation
WHERE difference IS NOT NULL;
-- 4G rose in 2024, overtaking 2G with a 5.61% market share gap
-- 5G overtook 3G in 2026


-- Drilling down to find when exactly
  WITH findings AS(
 SELECT 
    period,
    series,
	value,
    ROUND(value - LAG(value) OVER(PARTITION BY series ORDER BY period),2) difference_percent_points
FROM generation_share
)
SELECT *
FROM findings
ORDER BY difference_percent_points;
-- In May, 2024, 2G experience a sharp drop, losing 11.36 points in percentage of the market share value
-- In that same month, 4G gained 9.07 points 
-- In July, 2024, 4G overtook 2G becoming the dominating network generation
-- In July, 2026, 5G passed 3G in the market share value





-- Due to the increment of data usage, investigating whether broadband is keeping up with the data usage increment

SELECT *
FROM broadband;

ALTER TABLE broadband
MODIFY period DATE;



WITH base AS(
SELECT 
	YEAR(b.period) period,
    COUNT(b.period) number_of_months,
    ROUND(AVG(b.value),2) avg_broadband_subs,
    SUM(du.value * 1000.0)data_usage_value -- converting into GB
FROM broadband b 
LEFT JOIN data_usage_tb du
	ON b.period = du.period
WHERE b.period > '2022-12-01'
AND b.series = 'subscriptions'
GROUP BY YEAR(period)
)
SELECT *,
	ROUND(data_usage_value/avg_broadband_subs/number_of_months,2) monthly_sub_for_broadband,
    ROUND((avg_broadband_subs - LAG(avg_broadband_subs) OVER(ORDER BY period))
		/LAG(avg_broadband_subs) OVER(ORDER BY period) * 100.0, 2) broadband_sub_growth,
	ROUND((data_usage_value/number_of_months - LAG(data_usage_value/number_of_months) OVER(ORDER BY period))
		/LAG(data_usage_value/number_of_months) OVER(ORDER BY period) * 100.0, 2) usage_growth   
FROM base;
-- It is discovered that though the data usage is steadily increasing,
	-- the broadband strength is also increasing but not as quickly to keep up



-- Final investigation
--  Investigating which operator turns it's line into internet users the best

-- Using subscribers gsm and internet gsm to investigate
WITH initial AS(
SELECT 
	YEAR(ig.period) years,
    ig.series,
    ROUND(AVG(sg.value), 2) total_subs,
    ROUND(AVG(ig.value), 2) internet_subs
FROM subscribers_gsm sg
LEFT JOIN internet_gsm ig
	ON ig.series = sg.series
    AND ig.period = sg.period
GROUP BY YEAR(period), series
),
final AS(
SELECT
	*, ROUND(internet_subs/total_subs * 100.0, 2) internet_percentage,
   RANK() OVER(PARTITION BY years ORDER BY ROUND(internet_subs/total_subs * 100.0, 2) DESC) yearly_ranks
FROM initial
)
SELECT 
	series,
    COUNT(*) highest_internet_subs
FROM final
WHERE yearly_ranks = 1
GROUP BY series
-- MTN has converted the highest number of subs
	-- twice the number of the second place
-- Globacom came second


-- DONE.