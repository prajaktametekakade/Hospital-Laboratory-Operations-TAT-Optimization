-- =========================================
-- 01. DATABASE OVERVIEW
-- =========================================
USE hospital_lab_operations;
DESCRIBE orders;
SHOW tables;
SELECT * FROM orders
LIMIT 10;

DESCRIBE patients;
SELECT *
FROM patients
LIMIT 10;

DESCRIBE clinicians;
SELECT * FROM clinicians
LIMIT 10;

DESCRIBE tests;
SELECT * FROM tests
LIMIT 10;

DESCRIBE specimens;
SELECT * FROM specimens
LIMIT 10;

DESCRIBE results;
SELECT * FROM results
LIMIT 10;

DESCRIBE technologists;
SELECT * FROM technologists
LIMIT 10;

-- understand how much data each table contains before starting SQL analysis.

SELECT 'patients' AS Table_Name, COUNT(*) AS Total_Records FROM patients
UNION ALL
SELECT 'clinicians', COUNT(*) FROM clinicians
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'tests', COUNT(*) FROM tests
UNION ALL
SELECT 'specimens', COUNT(*) FROM specimens
UNION ALL
SELECT 'results', COUNT(*) FROM results
UNION ALL
SELECT 'technologists', COUNT(*) FROM technologists;

-- =========================================
-- 02. DATA QUALITY CHECKS
-- =========================================

-- Check missing values in the Patients table
SELECT
    COUNT(*) AS Total_Patients,
    SUM(record_no IS NULL) AS Missing_Record_No,
    SUM(first_name IS NULL) AS Missing_First_Name,
    SUM(last_name IS NULL) AS Missing_Last_Name,
    SUM(birth_date IS NULL) AS Missing_Birth_Date,
    SUM(sex IS NULL) AS Missing_Sex
FROM patients;

-- Check missing values in the Clinicians table
SELECT
    COUNT(*) AS Total_Clinicians,
    SUM(first_name IS NULL) AS Missing_First_Name,
    SUM(last_name IS NULL) AS Missing_Last_Name,
    SUM(department IS NULL) AS Missing_Department
FROM clinicians;

-- Check missing values in the Tests table
SELECT
    COUNT(*) AS Total_Tests,
    SUM(menu IS NULL) AS Missing_Menu,
    SUM(code IS NULL) AS Missing_Code,
    SUM(test_name IS NULL) AS Missing_Test_Name,
    SUM(unit IS NULL) AS Missing_Unit,
    SUM(ref_low IS NULL) AS Missing_Ref_Low,
    SUM(ref_high IS NULL) AS Missing_Ref_High,
    SUM(typical_value IS NULL) AS Missing_Typical_Value,
    SUM(spread IS NULL) AS Missing_Spread
FROM tests;

-- Check for missing (NULL) values in the Orders table
SELECT
    COUNT(*) AS Total_Orders,
    SUM(patient_id IS NULL) AS Missing_Patient_ID,
    SUM(clinician_id IS NULL) AS Missing_Clinician_ID,
    SUM(ordered_at IS NULL) AS Missing_Order_Date,
    SUM(priority IS NULL) AS Missing_Priority
FROM orders;

-- Check missing values in the specimens table.
SELECT
    COUNT(*) AS Total_Specimens,
    SUM(order_id IS NULL) AS Missing_Order_ID,
    SUM(collected_at IS NULL) AS Missing_Collection_Time,
    SUM(received_at IS NULL) AS Missing_Received_Time,
    SUM(collected_by IS NULL) AS Missing_Collected_By
FROM specimens;

-- check the results table for missing (NULL) values.
SELECT
    COUNT(*) AS Total_Results,
    SUM(specimen_id IS NULL) AS Missing_Specimen_ID,
    SUM(test_id IS NULL) AS Missing_Test_ID,
    SUM(order_id IS NULL) AS Missing_Order_ID,
    SUM(std_score IS NULL) AS Missing_Std_Score,
    SUM(deviation IS NULL) AS Missing_Deviation,
    SUM(result_value IS NULL) AS Missing_Result_Value,
    SUM(reported_at IS NULL) AS Missing_Reported_Time,
    SUM(reviewed_by_id IS NULL) AS Missing_Reviewer_ID,
    SUM(reviewed_at IS NULL) AS Missing_Review_Time,
    SUM(review_action IS NULL) AS Missing_Review_Action
FROM results;

--  missing-value check for the technologists table.
SELECT
    COUNT(*) AS Total_Technologists,
    SUM(first_name IS NULL) AS Missing_First_Name,
    SUM(last_name IS NULL) AS Missing_Last_Name,
    SUM(bench IS NULL) AS Missing_Bench
FROM technologists;

-- Check duplicate patient records
SELECT
    record_no,
    COUNT(*) AS Duplicate_Count
FROM patients
GROUP BY record_no
HAVING COUNT(*) > 1;

-- Check duplicate clinicians
SELECT
    first_name,
    last_name,
    department,
    COUNT(*) AS Duplicate_Count
FROM clinicians
GROUP BY
    first_name,
    last_name,
    department
HAVING COUNT(*) > 1;

-- Check duplicate orders
SELECT
    patient_id,
    clinician_id,
    ordered_at,
    priority,
    COUNT(*) AS Duplicate_Count
FROM orders
GROUP BY
    patient_id,
    clinician_id,
    ordered_at,
    priority
HAVING COUNT(*) > 1;

-- Check duplicate records in the Specimens table
SELECT
    order_id,
    collected_at,
    COUNT(*) AS Duplicate_Count
FROM specimens
GROUP BY
    order_id,
    collected_at
HAVING COUNT(*) > 1;

-- Check duplicate records in the Results table
SELECT
    specimen_id,
    test_id,
    COUNT(*) AS Duplicate_Count
FROM results
GROUP BY
    specimen_id,
    test_id
HAVING COUNT(*) > 1;

 -- Check duplicate test codes
SELECT
    code,
    COUNT(*) AS Duplicate_Count
FROM tests
GROUP BY code
HAVING COUNT(*) > 1;

-- let's check referential integrity in our Specimens table, means checking whether every specimen is linked to an existing order.
SELECT
    s.id AS Specimen_ID,
    s.order_id
FROM specimens s
LEFT JOIN orders o
    ON s.order_id = o.id
WHERE o.id IS NULL;

-- Check Results table relationships
SELECT
    r.specimen_id,
    r.test_id
FROM results r
LEFT JOIN specimens s
    ON r.specimen_id = s.id
WHERE s.id IS NULL;

-- Check whether every result references a valid test
SELECT
    r.specimen_id,
    r.test_id
FROM results r
LEFT JOIN tests t
    ON r.test_id = t.id
WHERE t.id IS NULL;

-- Check Orders-to-Patients relationship
SELECT
    o.id AS Order_ID,
    o.patient_id
FROM orders o
LEFT JOIN patients p
    ON o.patient_id = p.id
WHERE p.id IS NULL;

-- Check Orders-to-Clinicians relationship
SELECT
    o.id AS Order_ID,
    o.clinician_id
FROM orders o
LEFT JOIN clinicians c
    ON o.clinician_id = c.id
WHERE c.id IS NULL;

-- Check 1: Receipt time should not be before collection time
SELECT
    id AS Specimen_ID,
    collected_at,
    received_at
FROM specimens
WHERE collected_at IS NOT NULL
  AND received_at IS NOT NULL
  AND received_at < collected_at;

-- Check 2:  Report time should not be before collection time
SELECT
    r.specimen_id,
    r.test_id,
    s.collected_at,
    r.reported_at
FROM results r
JOIN specimens s
    ON r.specimen_id = s.id
WHERE s.collected_at IS NOT NULL
  AND r.reported_at IS NOT NULL
  AND r.reported_at < s.collected_at;

-- Check 3: Review time should not be before report time
SELECT
    specimen_id,
    test_id,
    reported_at,
    reviewed_at
FROM results
WHERE reported_at IS NOT NULL
  AND reviewed_at IS NOT NULL
  AND reviewed_at < reported_at;
  
-- Check whether reference ranges are logically consistent
SELECT
    id AS Test_ID,
    test_name AS Test_Name,
    ref_low,
    ref_high
FROM tests
WHERE ref_low > ref_high;

-- =========================================
-- 03. SQL ANALYSIS
-- =========================================

-- =========================================
-- 03B. AGGREGATION ANALYSIS:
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

-- =========================================
-- 03C. ADVANCED SQL ANALYSIS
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

-- =========================================
-- 03D. BUSINESS INSIGHTS
-- =========================================

-- Insight 1: Average TAT by Priority
-- Observation: STAT and Urgent tests show higher average TAT
-- than Routine tests in the analysed dataset.
-- Recommendation: Review the workflow for STAT and Urgent
-- samples to identify opportunities to improve turnaround time.

-- Insight 2: Average TAT by Laboratory Test
-- Observation: Total cholesterol, Haematocrit and White cell
-- count showed relatively higher average TAT in the dataset.
-- Recommendation: Review the processing workflow for these
-- tests to identify possible turnaround time delays.

-- Insight 3: Repeat Testing
-- Observation: Fasting glucose showed the highest repeat-testing
-- percentage among the analysed laboratory tests.
-- Recommendation: Review repeat-testing cases to identify
-- possible opportunities to improve testing accuracy and
-- reduce unnecessary repeat procedures.

-- Insight 4: Sample Collection-to-Laboratory Receipt Delay
-- Observation: Average sample transportation delay was
-- approximately 57–61 minutes across priorities.
-- Recommendation: Review sample transportation and handover
-- processes to identify opportunities to reduce delays.

-- Insight 5: Report Review Turnaround Time
-- Observation: Average report review time was approximately
-- 114–123 minutes across the three review actions.
-- Recommendation: Review the report verification and approval
-- workflow to identify opportunities to improve review efficiency.

-- Insight 6: Technician Workload Distribution
-- Observation: Report review volumes and average review times
-- varied across the four technicians.
-- Recommendation: Monitor workload distribution and review
-- allocation to support balanced laboratory operations.


