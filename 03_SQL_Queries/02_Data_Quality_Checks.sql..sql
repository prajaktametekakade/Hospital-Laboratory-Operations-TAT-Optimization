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