-- CSCI 7785 Mini Project, Part B
-- Correctness tests for the AI-suggested fragmentation.
-- Rules tested (Ozsu & Valduriez, distributed database design): completeness, reconstruction, disjointness.
-- Run after schema-and-data.sql and fragmentation-applied.sql.

.headers on
.mode list

SELECT '--- Fragment sizes ---' AS test;
SELECT 'PROJ1', COUNT(*) FROM PROJ1 UNION ALL SELECT 'PROJ2', COUNT(*) FROM PROJ2
UNION ALL SELECT 'PROJ3', COUNT(*) FROM PROJ3
UNION ALL SELECT 'ASG1', COUNT(*) FROM ASG1 UNION ALL SELECT 'ASG2', COUNT(*) FROM ASG2
UNION ALL SELECT 'ASG3', COUNT(*) FROM ASG3
UNION ALL SELECT 'EMP1', COUNT(*) FROM EMP1 UNION ALL SELECT 'EMP2', COUNT(*) FROM EMP2
UNION ALL SELECT 'EMP3', COUNT(*) FROM EMP3;

SELECT '--- COMPLETENESS + RECONSTRUCTION: rows in original but missing from union of fragments (must be 0) ---' AS test;
SELECT 'PROJ missing', COUNT(*) FROM (SELECT * FROM PROJ EXCEPT SELECT * FROM (SELECT * FROM PROJ1 UNION SELECT * FROM PROJ2 UNION SELECT * FROM PROJ3));
SELECT 'ASG missing',  COUNT(*) FROM (SELECT * FROM ASG  EXCEPT SELECT * FROM (SELECT * FROM ASG1  UNION SELECT * FROM ASG2  UNION SELECT * FROM ASG3));
SELECT 'EMP missing',  COUNT(*) FROM (SELECT * FROM EMP  EXCEPT SELECT * FROM (SELECT * FROM EMP1  UNION SELECT * FROM EMP2  UNION SELECT * FROM EMP3));

SELECT '--- RECONSTRUCTION: rows in union of fragments but not in original (must be 0) ---' AS test;
SELECT 'PROJ extra', COUNT(*) FROM (SELECT * FROM (SELECT * FROM PROJ1 UNION SELECT * FROM PROJ2 UNION SELECT * FROM PROJ3) EXCEPT SELECT * FROM PROJ);
SELECT 'ASG extra',  COUNT(*) FROM (SELECT * FROM (SELECT * FROM ASG1  UNION SELECT * FROM ASG2  UNION SELECT * FROM ASG3)  EXCEPT SELECT * FROM ASG);
SELECT 'EMP extra',  COUNT(*) FROM (SELECT * FROM (SELECT * FROM EMP1  UNION SELECT * FROM EMP2  UNION SELECT * FROM EMP3)  EXCEPT SELECT * FROM EMP);

SELECT '--- DISJOINTNESS: rows shared by two fragments (must be 0 for a correct fragmentation) ---' AS test;
SELECT 'PROJ1&PROJ2', COUNT(*) FROM (SELECT * FROM PROJ1 INTERSECT SELECT * FROM PROJ2);
SELECT 'PROJ1&PROJ3', COUNT(*) FROM (SELECT * FROM PROJ1 INTERSECT SELECT * FROM PROJ3);
SELECT 'PROJ2&PROJ3', COUNT(*) FROM (SELECT * FROM PROJ2 INTERSECT SELECT * FROM PROJ3);
SELECT 'ASG1&ASG2', COUNT(*) FROM (SELECT * FROM ASG1 INTERSECT SELECT * FROM ASG2);
SELECT 'ASG1&ASG3', COUNT(*) FROM (SELECT * FROM ASG1 INTERSECT SELECT * FROM ASG3);
SELECT 'ASG2&ASG3', COUNT(*) FROM (SELECT * FROM ASG2 INTERSECT SELECT * FROM ASG3);
SELECT 'EMP1&EMP2', COUNT(*) FROM (SELECT * FROM EMP1 INTERSECT SELECT * FROM EMP2);
SELECT 'EMP1&EMP3', COUNT(*) FROM (SELECT * FROM EMP1 INTERSECT SELECT * FROM EMP3);
SELECT 'EMP2&EMP3', COUNT(*) FROM (SELECT * FROM EMP2 INTERSECT SELECT * FROM EMP3);

SELECT '--- EMP duplicated rows (the disjointness evidence) ---' AS test;
SELECT 'in EMP1 and EMP3', ENO FROM (SELECT * FROM EMP1 INTERSECT SELECT * FROM EMP3);
SELECT 'in EMP2 and EMP3', ENO FROM (SELECT * FROM EMP2 INTERSECT SELECT * FROM EMP3);

SELECT '--- PAY replication: copies identical to original (differences must be 0) ---' AS test;
SELECT 'PAY vs PAY1', COUNT(*) FROM (SELECT * FROM PAY EXCEPT SELECT * FROM PAY1);
SELECT 'PAY vs PAY2', COUNT(*) FROM (SELECT * FROM PAY EXCEPT SELECT * FROM PAY2);
SELECT 'PAY vs PAY3', COUNT(*) FROM (SELECT * FROM PAY EXCEPT SELECT * FROM PAY3);

SELECT '--- The 3 common queries, run locally at one site ---' AS test;
SELECT 'Q1 Montreal employees', GROUP_CONCAT(ENAME, ', ') FROM EMP1 JOIN ASG1 ON EMP1.ENO = ASG1.ENO;
SELECT 'Q2 Vancouver projects', GROUP_CONCAT(PNAME || ' (' || BUDGET || ')', ', ') FROM PROJ2;
-- Q3 is "find the salary from the job title". The lookup by title is local at Site 1 (PAY1).
-- Finding an employee's title first is NOT local at Site 1 under the AI's EMP design:
-- E5 is stored only in EMP2 and EMP3. Under the corrected design (EMP replicated) it is local;
-- see the Q3 check at the end of fragmentation-corrected.sql.
SELECT 'Q3 salary for title Elec. Eng. (local PAY1)', SAL FROM PAY1 WHERE TITLE = 'Elec. Eng.';
