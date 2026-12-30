-- =========================================
-- 04. ADVANCED SQL ANALYSIS
-- =========================================

# Calculate laboratory turnaround time (TAT).TAT means the time taken between sample collection and report generation.
SELECT
    s.id AS Specimen_ID,
    s.order_id AS Order_ID,
    s.collected_at AS Collection_Time,
    r.reported_at AS Report_Time,
    TIMESTAMPDIFF(
        MINUTE,
        s.collected_at,
        r.reported_at
    ) AS TAT_Minutes
FROM specimens s
JOIN results r
    ON s.id = r.specimen_id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL;
  
-- understanding the report-review process.
SELECT
    review_action,
    COUNT(*) AS Total_Results
FROM results
GROUP BY review_action
ORDER BY Total_Results DESC;
--  Released: 367 results (approximately 90.2%) were released.
-- Repeated: 28 results (approximately 6.9%) were marked for repeat testing.
-- Phoned to ward: 12 results (approximately 2.9%) were communicated to the ward.

-- Which laboratory tests have the highest number of repeat results?
SELECT
    t.test_name AS Test_Name,
    COUNT(*) AS Repeat_Count
FROM results r
JOIN tests t
    ON r.test_id = t.id
WHERE r.review_action = 'repeated'
GROUP BY t.test_name
ORDER BY Repeat_Count DESC;
-- 1. Fasting glucose has the highest repeat count (5).
-- 2. Potassium and White cell count follow with 4 repeats each.

--  Repeat testing percentage by test
SELECT
    t.test_name AS Test_Name,
    COUNT(*) AS Total_Results,
    SUM(CASE
        WHEN r.review_action = 'repeated' THEN 1
        ELSE 0
    END) AS Repeat_Count,
    ROUND(
        100.0 * SUM(CASE
            WHEN r.review_action = 'repeated' THEN 1
            ELSE 0
        END) / COUNT(*), 2
    ) AS Repeat_Percentage
FROM results r
JOIN tests t
    ON r.test_id = t.id
GROUP BY t.test_name
HAVING Repeat_Count > 0
ORDER BY Repeat_Percentage DESC;
--  1. Fasting glucose has the highest repeat percentage at 11.63%.
-- 2. Potassium follows at 9.09%.
-- 3. Haematocrit has an 8.33% repeat rate.
-- 4. These tests should be prioritized for investigation to understand possible causes of repeat testing.

-- Repeat testing by priority
SELECT
    o.priority AS Priority,
    COUNT(*) AS Total_Results,
    SUM(
        CASE
            WHEN r.review_action = 'repeated' THEN 1
            ELSE 0
        END
    ) AS Repeat_Count,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN r.review_action = 'repeated' THEN 1
                ELSE 0
            END
        ) / COUNT(*), 2
    ) AS Repeat_Percentage
FROM results r
JOIN specimens s
    ON r.specimen_id = s.id
JOIN orders o
    ON s.order_id = o.id
GROUP BY o.priority
ORDER BY Repeat_Percentage DESC;

--  1. Urgent orders have the highest repeat percentage (8.82%).
-- 2. Stat orders have a repeat percentage of 7.14%.
-- 3. Routine orders have the highest number of repeats (15), mainly because they have the largest volume.
-- 4. Management should investigate why urgent tests have a higher repeat rate.

--  Sample collection to laboratory receipt delay
SELECT
    o.priority AS Priority,
    COUNT(*) AS Total_Samples,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            s.collected_at,
            s.received_at
        )), 2
    ) AS Average_Receipt_Delay_Minutes
FROM specimens s
JOIN orders o
    ON s.order_id = o.id
WHERE s.collected_at IS NOT NULL
  AND s.received_at IS NOT NULL
GROUP BY o.priority
ORDER BY Average_Receipt_Delay_Minutes DESC;
--  1. Routine samples have the highest average receipt delay (61.17 minutes).
--  2. Urgent samples have the lowest average delay (57.22 minutes).
-- 3. The difference between the highest and lowest average is approximately 4 minutes.

-- Identify the 10 samples with the longest turnaround time
SELECT
    o.id AS Order_ID,
    o.priority AS Priority,
    t.test_name AS Test_Name,
    s.collected_at AS Collection_Time,
    r.reported_at AS Report_Time,
    TIMESTAMPDIFF(
        MINUTE,
        s.collected_at,
        r.reported_at
    ) AS TAT_Minutes
FROM specimens s
JOIN results r
    ON s.id = r.specimen_id
JOIN orders o
    ON s.order_id = o.id
JOIN tests t
    ON r.test_id = t.id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
ORDER BY TAT_Minutes DESC
LIMIT 10;
-- # The longest recorded TAT is 454 minutes (7 hours 34 minutes).
-- Routine orders appear frequently among the longest-TAT results.
--  Creatinine appears more than once.
-- Order 36 has two different tests appearing in the delayed results.

-- Report review turnaround time
SELECT
    review_action AS Review_Action,
    COUNT(*) AS Total_Reports,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            reported_at,
            reviewed_at
        )), 2
    ) AS Average_Review_Time_Minutes
FROM results
WHERE reported_at IS NOT NULL
  AND reviewed_at IS NOT NULL
GROUP BY review_action
ORDER BY Average_Review_Time_Minutes DESC;
-- 1. Phoned to ward: Highest average review time at 122.50 minutes.
--  2. Released: 367 reports have an average review time of 120.78 minutes.
-- 3. Repeated: 28 reports have an average review time of 113.57 minutes.
-- The average review time is approximately two hours across all three actions.

-- Report review workload by technician.
SELECT
    reviewed_by_id AS Technician_ID,
    COUNT(*) AS Total_Reports_Reviewed,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            reported_at,
            reviewed_at
        )), 2
    ) AS Average_Review_Time_Minutes
FROM results
WHERE reviewed_by_id IS NOT NULL
  AND reported_at IS NOT NULL
  AND reviewed_at IS NOT NULL
GROUP BY reviewed_by_id
ORDER BY Total_Reports_Reviewed DESC;
-- 1. Technician 3 reviewed the highest number of reports (112).
--  2. Technician 2 has the highest average review time (129.33 minutes).
-- 3. Technician 1 has the lowest average review time (111.20 minutes).
-- 4. Technician 3 has the highest workload but a lower average review time than Technicians 2 and 4.
