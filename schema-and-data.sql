-- CSCI 7785 Mini Project, Part B (Option 2, AI-Assisted Database Fragmentation)
-- Base database BEFORE fragmentation. SQLite.
-- Schema follows the example database used throughout the course
-- (Ozsu & Valduriez): PAY, EMP, PROJ, ASG.
-- Sites: Site 1 = Montreal, Site 2 = Vancouver, Site 3 = New York.

DROP TABLE IF EXISTS ASG;
DROP TABLE IF EXISTS EMP;
DROP TABLE IF EXISTS PROJ;
DROP TABLE IF EXISTS PAY;

CREATE TABLE PAY (
    TITLE VARCHAR(30) PRIMARY KEY,
    SAL   INTEGER NOT NULL
);

CREATE TABLE EMP (
    ENO   VARCHAR(5) PRIMARY KEY,
    ENAME VARCHAR(40) NOT NULL,
    TITLE VARCHAR(30) NOT NULL REFERENCES PAY(TITLE)
);

CREATE TABLE PROJ (
    PNO    VARCHAR(5) PRIMARY KEY,
    PNAME  VARCHAR(40) NOT NULL,
    BUDGET INTEGER NOT NULL,
    LOC    VARCHAR(20) NOT NULL
);

CREATE TABLE ASG (
    ENO  VARCHAR(5) NOT NULL REFERENCES EMP(ENO),
    PNO  VARCHAR(5) NOT NULL REFERENCES PROJ(PNO),
    RESP VARCHAR(30) NOT NULL,
    DUR  INTEGER NOT NULL,
    PRIMARY KEY (ENO, PNO)
);

INSERT INTO PAY VALUES
    ('Elec. Eng.',  90000),
    ('Syst. Anal.', 85000),
    ('Mech. Eng.',  82000),
    ('Programmer',  70000),
    ('Consultant',  95000);

INSERT INTO EMP VALUES
    ('E1',  'James Smith',     'Elec. Eng.'),
    ('E2',  'Mary Jones',      'Syst. Anal.'),
    ('E3',  'John Brown',      'Mech. Eng.'),
    ('E4',  'Patricia Taylor', 'Programmer'),
    ('E5',  'Robert Wilson',   'Elec. Eng.'),
    ('E6',  'Jennifer Davis',  'Consultant'),
    ('E7',  'Michael Miller',  'Programmer'),
    ('E8',  'Linda Garcia',    'Syst. Anal.'),
    ('E9',  'William Anderson','Mech. Eng.'),
    ('E10', 'Elizabeth Thomas','Elec. Eng.'),
    ('E11', 'David Jackson',   'Consultant'),
    ('E12', 'Barbara White',   'Programmer');

INSERT INTO PROJ VALUES
    ('P1', 'Product X',       150000, 'Montreal'),
    ('P2', 'Product Y',       250000, 'Vancouver'),
    ('P3', 'CAD/CAM',         300000, 'New York'),
    ('P4', 'DBMS',            180000, 'Montreal'),
    ('P5', 'AI Platform',     400000, 'Vancouver'),
    ('P6', 'Instrumentation', 120000, 'New York'),
    ('P7', 'Web Portal',       90000, 'Montreal');

INSERT INTO ASG VALUES
    ('E1',  'P1', 'Manager',    12),
    ('E2',  'P1', 'Analyst',    24),
    ('E3',  'P2', 'Engineer',   18),
    ('E4',  'P2', 'Programmer', 12),
    ('E5',  'P3', 'Engineer',   24),
    ('E6',  'P3', 'Consultant',  6),
    ('E7',  'P4', 'Programmer', 12),
    ('E8',  'P5', 'Analyst',    18),
    ('E9',  'P5', 'Engineer',   24),
    ('E10', 'P6', 'Engineer',   12),
    ('E11', 'P7', 'Consultant',  9),
    ('E12', 'P7', 'Programmer', 15),
    ('E1',  'P3', 'Engineer',    8),
    ('E5',  'P5', 'Engineer',   10);
