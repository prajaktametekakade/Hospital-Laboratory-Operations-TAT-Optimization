-- =========================================
-- 04. AGGREGATION ANALYSIS:
-- =========================================
 
  -- Calculate overall laboratory TAT. 
  -- let's calculate the average, minimum and maximum TAT across all completed test results.
  SELECT
    COUNT(*) AS Total_Results,
    ROUND(AVG(TIMESTAMPDIFF(
        MINUTE,
        s.collected_at,
        r.reported_at
    )), 2) AS Average_TAT_Minutes,

    MIN(TIMESTAMPDIFF(
        MINUTE,
        s.collected_at,
        r.reported_at
    )) AS Minimum_TAT_Minutes,

    MAX(TIMESTAMPDIFF(
        MINUTE,
        s.collected_at,
        r.reported_at
    )) AS Maximum_TAT_Minutes

FROM specimens s
JOIN results r
    ON s.id = r.specimen_id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL;
 
 -- Laboratory test volume by category.
SELECT
    t.menu AS Test_Category,
    COUNT(*) AS Total_Tests
FROM tests t
JOIN results r
    ON t.id = r.test_id
GROUP BY t.menu
ORDER BY Total_Tests DESC;

-- Analyse workload by individual test name.
SELECT
    t.test_name AS Test_Name,
    COUNT(*) AS Total_Results
FROM tests t
JOIN results r
    ON t.id = r.test_id
GROUP BY t.test_name
ORDER BY Total_Results DESC;

--  Average TAT by individual laboratory test
SELECT
    t.test_name AS Test_Name,
    COUNT(*) AS Total_Results,
    ROUND(AVG(
        TIMESTAMPDIFF(
            MINUTE,
            s.collected_at,
            r.reported_at
        )
    ), 2) AS Average_TAT_Minutes
FROM tests t
JOIN results r
    ON t.id = r.test_id
JOIN specimens s
    ON r.specimen_id = s.id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
GROUP BY t.test_name
ORDER BY Average_TAT_Minutes DESC;

-- analyse average TAT by test category.
-- This will help us identify which laboratory category is taking the longest time to generate reports.

SELECT
    t.menu AS Test_Category,
    COUNT(*) AS Total_Results,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            s.collected_at,
            r.reported_at
        )), 2
    ) AS Average_TAT_Minutes
FROM tests t
JOIN results r
    ON t.id = r.test_id
JOIN specimens s
    ON r.specimen_id = s.id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
GROUP BY t.menu
ORDER BY Average_TAT_Minutes DESC;
-- All 407 records returned by this query belong to the routine_blood category. The average turnaround time is approximately 3 hours 50 minutes.

--  Average TAT by Priority
SELECT
    o.priority AS Priority,
    COUNT(*) AS Total_Results,
    ROUND(
        AVG(
            TIMESTAMPDIFF(
                MINUTE,
                s.collected_at,
                r.reported_at
            )
        ), 2
    ) AS Average_TAT_Minutes
FROM specimens s
JOIN results r
    ON s.id = r.specimen_id
JOIN orders o
    ON s.order_id = o.id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
GROUP BY o.priority
ORDER BY Average_TAT_Minutes;

--  Daily TAT trend
SELECT
    DATE(s.collected_at) AS Collection_Date,
    COUNT(*) AS Total_Results,
    ROUND(
        AVG(TIMESTAMPDIFF(
            MINUTE,
            s.collected_at,
            r.reported_at
        )), 2
    ) AS Average_TAT_Minutes
FROM specimens s
JOIN results r
    ON s.id = r.specimen_id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
GROUP BY DATE(s.collected_at)
ORDER BY Collection_Date;
