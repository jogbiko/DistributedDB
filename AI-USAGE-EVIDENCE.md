# AI Usage Evidence

Every prompt sent to the AI tool and every output received, word for word.
AI tool: Gemini (model gemini-3.5-flash-lite, via API). Dates: 2026-11-27.

============================================================
PROMPT 1 (as sent)
============================================================

We have a small relational database for a company with offices in Montreal, Vancouver, and New York. The schema is:

- EMP(ENO, ENAME, TITLE) - employees. ENO is the primary key.
- PAY(TITLE, SAL) - the salary for each job title. TITLE is the primary key.
- PROJ(PNO, PNAME, BUDGET, LOC) - projects. PNO is the primary key. LOC is the city where the project is located.
- ASG(ENO, PNO, RESP, DUR) - which employee works on which project, with their responsibility and duration in months. (ENO, PNO) is the primary key.

The sample data is:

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

The database will be distributed across three sites, one in each city: Site 1 in Montreal, Site 2 in Vancouver, Site 3 in New York. The most common queries are:

1. List the employees working on the projects located in a given city.
2. List all the projects in a given city, with their budgets.
3. Find the salary of an employee, from their job title.

Suggest a fragmentation strategy for this database. For every relation you fragment, state:

- whether the fragmentation is primary horizontal, derived horizontal, or vertical;
- the exact fragmentation predicates (for horizontal fragmentation) or the exact attribute sets (for vertical fragmentation);
- which site each fragment is stored at;
- how the original relation is reconstructed from its fragments.

Also explain briefly why your strategy fits the query patterns above.
============================================================
OUTPUT 1 (as received)
============================================================


Based on the query patterns and the physical distribution of the company across Montreal, Vancouver, and New York, a distributed database fragmentation strategy can be designed using **Primary Horizontal Fragmentation (PHF)**, **Derived Horizontal Fragmentation (DHF)**, and **Vertical Fragmentation (VF)**.

Here is the complete fragmentation strategy:

---

### 1. Fragmentation of the `PROJ` Relation
* **Type:** Primary Horizontal Fragmentation (PHF) based on the project location (`LOC`).
* **Predicates:**
  * $\text{PROJ}_1 = \sigma_{\text{LOC} = \text{'Montreal'}} (\text{PROJ})$
  * $\text{PROJ}_2 = \sigma_{\text{LOC} = \text{'Vancouver'}} (\text{PROJ})$
  * $\text{PROJ}_3 = \sigma_{\text{LOC} = \text{'New York'}} (\text{PROJ})$
* **Sites:**
  * $\text{PROJ}_1 \to$ Site 1 (Montreal)
  * $\text{PROJ}_2 \to$ Site 2 (Vancouver)
  * $\text{PROJ}_3 \to$ Site 3 (New York)
* **Reconstruction:** Union ($\cup$) of all fragments:  
  $\text{PROJ} = \text{PROJ}_1 \cup \text{PROJ}_2 \cup \text{PROJ}_3$

---

### 2. Fragmentation of the `ASG` Relation
* **Type:** Derived Horizontal Fragmentation (DHF) based on its join relationship with `PROJ`. An assignment is stored at the site of the project it is associated with.
* **Predicates:**
  * $\text{ASG}_1 = \text{ASG} \ltimes \text{PROJ}_1 = \sigma_{\text{PNO} \in \text{PROJ}_1}(\text{ASG})$
  * $\text{ASG}_2 = \text{ASG} \ltimes \text{PROJ}_2 = \sigma_{\text{PNO} \in \text{PROJ}_2}(\text{ASG})$
  * $\text{ASG}_3 = \text{ASG} \ltimes \text{PROJ}_3 = \sigma_{\text{PNO} \in \text{PROJ}_3}(\text{ASG})$
* **Sites:**
  * $\text{ASG}_1 \to$ Site 1 (Montreal)
  * $\text{ASG}_2 \to$ Site 2 (Vancouver)
  * $\text{ASG}_3 \to$ Site 3 (New York)
* **Reconstruction:** Union ($\cup$) of all fragments:  
  $\text{ASG} = \text{ASG}_1 \cup \text{ASG}_2 \cup \text{ASG}_3$

---

### 3. Fragmentation of the `EMP` Relation
* **Type:** Derived Horizontal Fragmentation (DHF) based on `ASG`. An employee is fragmented based on where their assignments are located. *(Note: If an employee works on projects in multiple cities, their record can be replicated or partitioned; using semijoins with the fragmented `ASG` table ensures local availability for project-related queries).*
* **Predicates:**
  * $\text{EMP}_1 = \text{EMP} \ltimes \text{ASG}_1$
  * $\text{EMP}_2 = \text{EMP} \ltimes \text{ASG}_2$
  * $\text{EMP}_3 = \text{EMP} \ltimes \text{ASG}_3$
* **Sites:**
  * $\text{EMP}_1 \to$ Site 1 (Montreal)
  * $\text{EMP}_2 \to$ Site 2 (Vancouver)
  * $\text{EMP}_3 \to$ Site 3 (New York)
* **Reconstruction:** Union ($\cup$) of all fragments (with duplicate elimination if employees work across multiple sites):  
  $\text{EMP} = \text{EMP}_1 \cup \text{EMP}_2 \cup \text{EMP}_3$

---

### 4. Fragmentation of the `PAY` Relation
* **Type:** Since `PAY` is small and referenced globally by all employees to determine salaries (Query 3), it is best to **replicate** the entire relation at all sites rather than fragmenting it.
* **Attribute Set:** $(\text{TITLE}, \text{SAL})$ (complete relation)
* **Sites:** Stored in full at Site 1, Site 2, and Site 3.
* **Reconstruction:** $\text{PAY} = \text{PAY}_1 = \text{PAY}_2 = \text{PAY}_3$ (Identical copies).

---

### Explanation: Why This Strategy Fits the Query Patterns

1. **Query 1 (*List employees working on projects in a given city*):**  
   Because `PROJ`, `ASG`, and `EMP` are co-fragmented locally by city (using primary and derived horizontal fragmentation), this query can be executed **entirely locally** at each respective site (e.g., Montreal queries only access $\text{PROJ}_1$, $\text{ASG}_1$, and $\text{EMP}_1$) with **zero inter-site network traffic (joins are local)**.
2. **Query 2 (*List all projects in a given city with budgets*):**  
   This directly targets the Primary Horizontal Fragments of `PROJ` (`LOC = 'given city'`). A query issued in Vancouver accesses only $\text{PROJ}_2$ locally, resulting in optimal local processing.
3. **Query 3 (*Find the salary of an employee from their job title*):**  
   By fully replicating the small `PAY` table across all three sites, any site can immediately look up a salary locally using the employee's `TITLE` without needing to perform remote joins across the network.

============================================================
PROMPT 2 (as sent)
============================================================

In the fragmentation strategy you suggested for our database (EMP, PAY, PROJ, ASG distributed over sites in Montreal, Vancouver and New York), you fragmented EMP by derived horizontal fragmentation from ASG: EMP1 = EMP semijoin ASG1, EMP2 = EMP semijoin ASG2, EMP3 = EMP semijoin ASG3, where ASG1, ASG2, ASG3 hold the assignments for the projects in each city.

In our sample data, employee E1 works on project P1 (Montreal) and on project P3 (New York), and employee E5 works on project P3 (New York) and on project P5 (Vancouver).

Question: does your EMP fragmentation satisfy the three correctness rules of fragmentation, completeness, reconstruction, and disjointness? Answer rule by rule, and if any rule fails, show exactly which rows cause the failure and how the design should be fixed.
============================================================
OUTPUT 2 (as received)
============================================================


Let's evaluate the proposed derived horizontal fragmentation of the **EMP** relation against the three correctness rules of data distribution: **Completeness**, **Reconstruction**, and **Disjointness**. 

Based on your description:
* **ASG1** (Montreal) contains assignments for Montreal projects.
* **ASG2** (Vancouver) contains assignments for Vancouver projects.
* **ASG3** (New York) contains assignments for New York projects.
* **Employee E1** works on P1 (Montreal) and P3 (New York). Therefore, E1's assignment tuples exist in both **ASG1** and **ASG3**.
* **Employee E5** works on P3 (New York) and P5 (Vancouver). Therefore, E5's assignment tuples exist in both **ASG3** and **ASG2**.

Here is the evaluation rule by rule:

---

### 1. Completeness
* **Rule:** If a relation instance $R$ is decomposed into fragments $R_1, R_2, \dots, R_n$, each data item (row) in $R$ must appear in at least one fragment.
* **Evaluation:** **PASS** (Assuming all employees in EMP have at least one assignment in ASG). 
* **Reason:** Since every employee in EMP is assigned to at least one project, their corresponding ID will appear in at least one of the ASG fragments (ASG1, ASG2, or ASG3). Through the semijoin, every employee will be captured in at least one EMP fragment.

---

### 2. Reconstruction
* **Rule:** The original relation $R$ must be derivable from the fragments using valid relational operators (typically union $\cup$).
* **Evaluation:** **PASS**
* **Reason:** The original relation can be reconstructed using the union of the fragments: $\text{EMP} = \text{EMP}_1 \cup \text{EMP}_2 \cup \text{EMP}_3$. Because the semijoin ($\ltimes$) acts as a filter based on the primary relation (ASG), taking the union of the resulting fragments yields the exact set of employees who have valid project assignments.

---

### 3. Disjointness
* **Rule:** If a data item (row) $r$ appears in fragment $R_i$, it should not appear in any other fragment $R_j$ ($i \neq j$). Fragments should be mutually exclusive.
* **Evaluation:** **FAIL** ❌
* **Which rows cause the failure?** 
  * **Employee E1:** E1 works on project P1 (Montreal) and P3 (New York). Therefore, E1 qualifies for **EMP1** (via ASG1) *and* **EMP3** (via ASG3). E1 will be duplicated in both sites.
  * **Employee E5:** E5 works on project P3 (New York) and P5 (Vancouver). Therefore, E5 qualifies for **EMP3** (via ASG3) *and* **EMP2** (via ASG2). E5 will be duplicated in both sites.

---

### How to Fix the Design

Derived horizontal fragmentation based on a Many-to-Many relationship (like EMP to PROJ via ASG) **inherently violates disjointness** if employees can work on projects in multiple cities. 

To fix this and satisfy **Disjointness** (while keeping Completeness and Reconstruction), you have two main options:

#### Fix Option A: Change to Primary Horizontal Fragmentation on EMP
Instead of deriving EMP from ASG, fragment EMP directly based on an attribute native to the EMP table—such as the employee's primary work location (`EMP.Location`):
* **EMP1:** $\sigma_{\text{Location} = \text{'Montreal'}}(\text{EMP})$
* **EMP2:** $\sigma_{\text{Location} = \text{'Vancouver'}}(\text{EMP})$
* **EMP3:** $\sigma_{\text{Location} = \text{'New York'}}(\text{EMP})$
* *Result:* Each employee belongs to exactly one site based on where they are based, satisfying disjointness.

#### Fix Option B: Redefine the Rule to Allow Overlap (Replication)
If employees *must* be fragmented based on their project assignments, strict disjointness is mathematically impossible for multi-project employees. In distributed database theory, **overlap is sometimes permitted** for performance reasons (e.g., if E1 needs to be accessed frequently in both Montreal and New York). If you choose this path, you must accept that Disjointness fails, but manage EMP as a **replicating/overlapping** fragment rather than a strictly partitioned one.
