USE hospital_lab_operations;

-- =========================================
-- 01. DATABASE OVERVIEW
-- =========================================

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
