-- ============================================================================
-- Project: Decarbonizing Brent's Housing Stock: Domestic EPC & Retrofit Strategy
-- Author: Fanfan
-- Platform: Google BigQuery (Standard SQL)
-- Dataset: London Borough of Brent Domestic EPC Certificates & Recommendations
-- Period: January 2017 – November 2026
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 0. DATA CLEANING & DEDUPLICATION (Base View / CTE Logic)
-- Standardizes lodgement dates, retains the latest certificate per UPRN/address,
-- and filters out invalid energy rating records.
-- ----------------------------------------------------------------------------
WITH cleaned_certificates AS (
  SELECT
    LMK_KEY,
    UPRN,
    ADDRESS,
    POSTCODE,
    CURRENT_ENERGY_RATING,
    POTENTIAL_ENERGY_RATING,
    SAFE_CAST(CURRENT_ENERGY_EFFICIENCY AS FLOAT64) AS current_score,
    SAFE_CAST(POTENTIAL_ENERGY_EFFICIENCY AS FLOAT64) AS potential_score,
    SAFE_CAST(CO2_EMISSIONS_CURRENT AS FLOAT64) AS co2_current,
    SAFE_CAST(CO2_EMISSIONS_POTENTIAL AS FLOAT64) AS co2_potential,
    SAFE_CAST(HEATING_COST_CURRENT AS FLOAT64) AS heating_cost_current,
    SAFE_CAST(HEATING_COST_POTENTIAL AS FLOAT64) AS heating_cost_potential,
    PROPERTY_TYPE,
    BUILT_FORM,
    TENURE,
    CONSTRUCTION_AGE_BAND,
    SAFE_CAST(LODGEMENT_DATE AS DATE) AS lodgement_date
  FROM `brent_epc.certificates_raw`
  WHERE CURRENT_ENERGY_RATING IN ('A', 'B', 'C', 'D', 'E', 'F', 'G')
    AND SAFE_CAST(LODGEMENT_DATE AS DATE) BETWEEN '2017-01-01' AND '2026-11-30'
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY COALESCE(CAST(UPRN AS STRING), CONCAT(ADDRESS, '_', POSTCODE))
    ORDER BY SAFE_CAST(LODGEMENT_DATE AS DATE) DESC
  ) = 1
)

-- ----------------------------------------------------------------------------
-- 1. EPC RATING DISTRIBUTION & CARBON INTENSITY
-- Output: 01_epc_rating_distribution.csv
-- Objective: Quantify housing stock distribution across EPC Bands A–G and
-- benchmark current CO2 emissions and efficiency scores.
-- ----------------------------------------------------------------------------
SELECT
  CURRENT_ENERGY_RATING AS current_energy_rating,
  COUNT(LMK_KEY) AS property_count,
  ROUND(COUNT(LMK_KEY) * 100.0 / SUM(COUNT(LMK_KEY)) OVER (), 2) AS pct_of_stock,
  ROUND(AVG(current_score), 2) AS avg_current_score,
  ROUND(AVG(potential_score), 2) AS avg_potential_score,
  ROUND(AVG(co2_current), 3) AS avg_co2_tonnes,
  ROUND(SUM(co2_current), 1) AS total_co2_tonnes
FROM cleaned_certificates
GROUP BY CURRENT_ENERGY_RATING
ORDER BY CURRENT_ENERGY_RATING ASC;


-- ----------------------------------------------------------------------------
-- 2. CONSTRUCTION ERA EFFICIENCY & HEATING SAVINGS BENCHMARK
-- Output: 02_construction_age_benchmark.csv
-- Objective: Compare baseline EPC performance and achievable annual heating
-- bill savings across historical building age cohorts.
-- ----------------------------------------------------------------------------
SELECT
  CASE
    WHEN CONSTRUCTION_AGE_BAND LIKE '%before 1900%' THEN 'Before 1900'
    WHEN CONSTRUCTION_AGE_BAND LIKE '%1900-1929%' THEN '1900-1929'
    WHEN CONSTRUCTION_AGE_BAND LIKE '%1930-1949%' THEN '1930-1949'
    WHEN CONSTRUCTION_AGE_BAND LIKE '%1950-1966%'
      OR CONSTRUCTION_AGE_BAND LIKE '%1967-1975%' THEN '1950-1975'
    WHEN CONSTRUCTION_AGE_BAND LIKE '%1976-1982%'
      OR CONSTRUCTION_AGE_BAND LIKE '%1983-1990%'
      OR CONSTRUCTION_AGE_BAND LIKE '%1991-1995%'
      OR CONSTRUCTION_AGE_BAND LIKE '%1996-2002%' THEN '1976-2002'
    ELSE '2003-Present / Other'
  END AS age_group,
  COUNT(LMK_KEY) AS property_count,
  ROUND(AVG(current_score), 2) AS avg_current_score,
  ROUND(AVG(potential_score), 2) AS avg_potential_score,
  ROUND(AVG(heating_cost_current - heating_cost_potential), 1) AS avg_heating_saving_gbp
FROM cleaned_certificates
WHERE CONSTRUCTION_AGE_BAND IS NOT NULL
  AND CONSTRUCTION_AGE_BAND NOT IN ('INVALID!', 'NO DATA!')
GROUP BY age_group
ORDER BY
  CASE age_group
    WHEN 'Before 1900' THEN 1
    WHEN '1900-1929' THEN 2
    WHEN '1930-1949' THEN 3
    WHEN '1950-1975' THEN 4
    WHEN '1976-2002' THEN 5
    ELSE 6
  END;


-- ----------------------------------------------------------------------------
-- 3. TENURE & PROPERTY TYPE RETROFIT UPLIFT POTENTIAL
-- Output: 03_tenure_property_type_comparison.csv
-- Objective: Identify high-leverage tenure and building typology segments
-- for Minimum Energy Efficiency Standards (MEES) and grant targeting.
-- ----------------------------------------------------------------------------
SELECT
  CASE
    WHEN LOWER(TENURE) LIKE '%owner%' THEN 'Owner-Occupied'
    WHEN LOWER(TENURE) LIKE '%private%' THEN 'Private Rented'
    WHEN LOWER(TENURE) LIKE '%social%' THEN 'Social Rented'
    ELSE 'Other / Unknown'
  END AS tenure_group,
  PROPERTY_TYPE AS property_type,
  COUNT(LMK_KEY) AS property_count,
  ROUND(AVG(current_score), 2) AS avg_current_score,
  ROUND(AVG(potential_score), 2) AS avg_potential_score,
  ROUND(AVG(potential_score - current_score), 2) AS avg_score_uplift,
  ROUND(AVG(co2_current - co2_potential), 3) AS avg_co2_saving_tonnes
FROM cleaned_certificates
WHERE TENURE IS NOT NULL
  AND LOWER(TENURE) NOT LIKE '%unknown%'
  AND LOWER(TENURE) NOT LIKE '%no data%'
  AND PROPERTY_TYPE IN ('House', 'Flat', 'Maisonette', 'Bungalow')
GROUP BY tenure_group, property_type
HAVING COUNT(LMK_KEY) >= 50
ORDER BY avg_score_uplift DESC;


-- ----------------------------------------------------------------------------
-- 4. TOP 10 RETROFIT MEASURES ACROSS ALL STOCK (SUPPORTING ANALYSIS)
-- Output: 04_top10_retrofit_measures_all.csv
-- Objective: Rank the most frequently recommended interventions across the
-- entire residential stock regardless of baseline EPC rating.
-- ----------------------------------------------------------------------------
SELECT
  r.IMPROVEMENT_DESCR_TEXT AS retrofit_measure,
  COUNT(DISTINCT c.LMK_KEY) AS recommended_property_count,
  ROUND(AVG(c.heating_cost_current - c.heating_cost_potential), 1) AS avg_heating_saving_gbp,
  ROUND(AVG(c.co2_current - c.co2_potential), 3) AS avg_co2_saving_tonnes
FROM cleaned_certificates c
INNER JOIN `brent_epc.recommendations_raw` r
  ON c.LMK_KEY = r.LMK_KEY
WHERE r.IMPROVEMENT_DESCR_TEXT IS NOT NULL
GROUP BY retrofit_measure
ORDER BY recommended_property_count DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- 5. TARGETED D–G RETROFIT PRIORITIES BY PROPERTY TYPE (HOUSE VS. FLAT)
-- Output: 05_defg_target_retrofit_priorities.csv
-- Objective: Isolate high-impact retrofit measures specifically for
-- underperforming Band D–G dwellings, segmented by House vs. Flat.
-- ----------------------------------------------------------------------------
SELECT
  r.IMPROVEMENT_DESCR_TEXT AS retrofit_measure,
  CASE
    WHEN c.PROPERTY_TYPE IN ('House', 'Bungalow') THEN 'House'
    ELSE 'Flat'
  END AS property_category,
  COUNT(DISTINCT c.LMK_KEY) AS target_property_count,
  ROUND(AVG(c.heating_cost_current - c.heating_cost_potential), 1) AS avg_heating_saving_gbp,
  ROUND(AVG(c.co2_current - c.co2_potential), 3) AS avg_co2_saving_tonnes
FROM cleaned_certificates c
INNER JOIN `brent_epc.recommendations_raw` r
  ON c.LMK_KEY = r.LMK_KEY
WHERE c.CURRENT_ENERGY_RATING IN ('D', 'E', 'F', 'G')
  AND c.PROPERTY_TYPE IN ('House', 'Bungalow', 'Flat', 'Maisonette')
  AND r.IMPROVEMENT_DESCR_TEXT IS NOT NULL
GROUP BY retrofit_measure, property_category
QUALIFY SUM(COUNT(DISTINCT c.LMK_KEY)) OVER (PARTITION BY retrofit_measure) >= 5000
ORDER BY
  SUM(COUNT(DISTINCT c.LMK_KEY)) OVER (PARTITION BY retrofit_measure) DESC,
  property_category ASC;
