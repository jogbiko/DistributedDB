-- CSCI 7785 Mini Project, Part B
-- CORRECTED design after testing the AI strategy (see testing-record.md).
--
-- What changed and why:
-- The AI's derived fragmentation of EMP fails the disjointness rule:
-- employees who work on projects in two cities (E1 and E5 in our data)
-- land in two fragments at once. ASG partitioned by project city does not
-- partition EMP, because one employee can hold assignments in many cities.
--
-- Correction: EMP is NOT fragmented. Like PAY, it is a small relation
-- (12 rows) that every site needs for local joins, so it is replicated
-- in full at all three sites. Replication is an allocation decision,
-- not a fragmentation, so the fragmentation correctness rules are not
-- violated. The cost is update propagation: a change to an employee row
-- must be applied to three copies. PROJ and ASG keep the AI's fragmentation,
-- which passed all three correctness rules in testing.
--
-- Final design:
--   Site 1 (Montreal): PROJ1, ASG1, EMP (copy), PAY (copy)
--   Site 2 (Vancouver): PROJ2, ASG2, EMP (copy), PAY (copy)
--   Site 3 (New York):  PROJ3, ASG3, EMP (copy), PAY (copy)
-- Run after schema-and-data.sql and fragmentation-applied.sql.

.headers on
.mode list

DROP TABLE IF EXISTS EMP_AT1; DROP TABLE IF EXISTS EMP_AT2; DROP TABLE IF EXISTS EMP_AT3;
CREATE TABLE EMP_AT1 AS SELECT * FROM EMP;  -- full copy at Site 1
CREATE TABLE EMP_AT2 AS SELECT * FROM EMP;  -- full copy at Site 2
CREATE TABLE EMP_AT3 AS SELECT * FROM EMP;  -- full copy at Site 3

-- Sanity check: every copy identical to the original (all three must print 0).
SELECT 'EMP vs EMP_AT1', COUNT(*) FROM (SELECT * FROM EMP EXCEPT SELECT * FROM EMP_AT1);
SELECT 'EMP vs EMP_AT2', COUNT(*) FROM (SELECT * FROM EMP EXCEPT SELECT * FROM EMP_AT2);
SELECT 'EMP vs EMP_AT3', COUNT(*) FROM (SELECT * FROM EMP EXCEPT SELECT * FROM EMP_AT3);

-- The common queries, now answered with local data only at Site 1.
SELECT 'Q1 Montreal employees (EMP_AT1 + ASG1)', GROUP_CONCAT(ENAME, ', ') FROM EMP_AT1 JOIN ASG1 ON EMP_AT1.ENO = ASG1.ENO;
SELECT 'Q3 salary of E5 (EMP_AT1 + PAY1)', SAL FROM PAY1 WHERE TITLE = (SELECT TITLE FROM EMP_AT1 WHERE ENO = 'E5');
