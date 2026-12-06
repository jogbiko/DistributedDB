# Exploring the Role of AI in Distributed Database Development

CSCI 7785 Distributed Database Systems, Mini Research and Programming Project
Bonaventure Nwigwe and Joy Eboshogwe Ogbiko, Fairleigh Dickinson University, Vancouver

GitHub repository: https://github.com/jogbiko/DistributedDB

## What this project contains

| File | What it is |
|---|---|
| `README.md` | This file: what the project contains and how to run it. |
| `Part-A-Research-Report.pdf` (and `.docx`) | Part A: how AI supports distributed database development (IEEE format), answering the five set questions, with references. |
| `AI-USAGE-EVIDENCE.md` | Every prompt sent to the AI (Gemini) and every output received, word for word, each followed by our evaluation. |
| `schema-and-data.sql` | Base database: EMP, PAY, PROJ, ASG with sample data. |
| `fragmentation-applied.sql` | The AI-suggested fragmentation, applied exactly as proposed. |
| `tests.sql` | Correctness tests: completeness, reconstruction, disjointness, plus the common queries. |
| `test-results.txt` | Output of `tests.sql` from our own run (step 3 below). |
| `fragmentation-corrected.sql` | Our corrected design (EMP replicated instead of derived-fragmented) with its checks. |
| `testing-record.md` | Rule-by-rule test results and our analysis. |

Submitted separately (not in this repository): Part C, the Reflections Word document (`Part-C-Evaluation-and-Reflection.docx`), and the presentation slides (`Presentation-Dec-11.pptx`).

**Part B, Option 2 (AI-Assisted Database Fragmentation):** a small company database over three sites (Montreal, Vancouver, New York). An AI tool (Gemini) suggested a fragmentation strategy; we applied it, tested it against the fragmentation correctness rules, and corrected the part that failed.

## How to run the practical work

You need the SQLite 3 command-line shell (`sqlite3`). No server and nothing else to install. The scripts use shell commands (`.headers`, `.mode`), so run them with `sqlite3`, not through another SQLite library.

From the folder that contains the `.sql` files:

```bash
# 1. Create the base database
sqlite3 project.db < schema-and-data.sql

# 2. Apply the AI-suggested fragmentation exactly as the AI proposed it
sqlite3 project.db < fragmentation-applied.sql

# 3. Run the correctness tests (completeness, reconstruction, disjointness) and the common queries
sqlite3 project.db < tests.sql                      # prints to the screen
sqlite3 project.db < tests.sql > test-results.txt   # or save it to a file

# 4. Apply our correction (EMP replicated instead of derived-fragmented) and run its checks
sqlite3 project.db < fragmentation-corrected.sql
```

To start over, delete `project.db` and repeat from step 1.

## Sample inputs and expected results

Sample input data is inside `schema-and-data.sql`: PAY 5 rows, EMP 12 rows, PROJ 7 rows (Montreal 3, Vancouver 2, New York 2), ASG 14 rows.

Expected results when `tests.sql` runs:

- Fragment sizes: PROJ 3/2/2, ASG 5/5/4, EMP 5/5/4 across the three sites.
- Completeness and reconstruction checks print 0 missing and 0 extra rows for every relation.
- Disjointness checks print 0 everywhere **except** the AI's EMP fragmentation: EMP1 ∩ EMP3 = 1 row (E1) and EMP2 ∩ EMP3 = 1 row (E5). This failure is the main finding of the project; it is analysed in `testing-record.md` and corrected in `fragmentation-corrected.sql`.
- The common queries at the end of `tests.sql` return: the five employees working on Montreal projects (James Smith, Mary Jones, Michael Miller, David Jackson, Barbara White); Product Y (250000) and AI Platform (400000) for Vancouver; and salary 90000 for the title Elec. Eng.

Expected results when `fragmentation-corrected.sql` runs: three differences of 0 (every EMP copy identical to the original), the same five Montreal employees from local data, and salary 90000 for employee E5 found with local data only.

## Final design (after correction)

| Site | Contents |
|---|---|
| Site 1, Montreal | PROJ1, ASG1, EMP (full copy), PAY (full copy) |
| Site 2, Vancouver | PROJ2, ASG2, EMP (full copy), PAY (full copy) |
| Site 3, New York | PROJ3, ASG3, EMP (full copy), PAY (full copy) |

Cost of the design: EMP and PAY are replicated, so a change to an employee or a salary must be applied to all three copies.
