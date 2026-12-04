# Part B — Testing Record

**Date:** 2026-11-27
**AI tool under test:** Gemini (gemini-3.5-flash-lite, via API)
**Database:** EMP, PAY, PROJ, ASG (see schema-and-data.sql). PAY 5 rows, EMP 12, PROJ 7, ASG 14.
**Sites:** Site 1 Montreal, Site 2 Vancouver, Site 3 New York.
**Method:** the AI strategy was applied exactly as suggested (fragmentation-applied.sql), then tested in SQLite against the three correctness rules of fragmentation (Özsu & Valduriez, distributed database design): completeness, reconstruction, disjointness. Tests are in tests.sql; run instructions and expected results are in README.md.

## Fragment sizes produced by the AI strategy

| Fragment | Rows | Fragment | Rows | Fragment | Rows |
|---|---|---|---|---|---|
| PROJ1 (Montreal) | 3 | ASG1 | 5 | EMP1 | 5 |
| PROJ2 (Vancouver) | 2 | ASG2 | 5 | EMP2 | 5 |
| PROJ3 (New York) | 2 | ASG3 | 4 | EMP3 | 4 |

## Rule-by-rule results

### PROJ — primary horizontal fragmentation on LOC: PASS on all three rules
- Completeness: 0 rows of PROJ missing from PROJ1 ∪ PROJ2 ∪ PROJ3.
- Reconstruction: union of the fragments returns exactly PROJ (0 extra rows).
- Disjointness: all pairwise intersections are empty (0, 0, 0).
- Verdict: the AI's predicates (LOC = 'Montreal' / 'Vancouver' / 'New York') are complete and disjoint for this data because every project has exactly one location and the three predicates cover every location value present.

### ASG — derived horizontal fragmentation following PROJ: PASS on all three rules
- Completeness: 0 rows missing. Reconstruction: exact (0 extra). Disjointness: all intersections empty.
- Verdict: correct, because each ASG row references exactly one project, so partitioning projects partitions assignments cleanly.

### EMP — derived horizontal fragmentation following ASG: FAILS disjointness
- Completeness: 0 rows missing (passes on this data — see the caveat below).
- Reconstruction: the union returns exactly EMP (0 extra rows), because union works on sets and removes duplicates.
- **Disjointness: FAIL.** EMP1 ∩ EMP3 = {E1}; EMP2 ∩ EMP3 = {E5}. The fragments hold 14 rows for a 12-row relation.
  - E1 works on P1 (Montreal) and P3 (New York), so E1 lands in both EMP1 and EMP3.
  - E5 works on P3 (New York) and P5 (Vancouver), so E5 lands in both EMP2 and EMP3.
- Why it happens: ASG partitioned by project city does not partition EMP, because the EMP-to-ASG relationship is one-to-many across cities. One employee can hold assignments in several cities, so a semijoin derivation copies that employee into every matching fragment. In owner/member terms, ASG is the owner and EMP the member, but an EMP row matches many ASG rows, so the condition that each member tuple joins exactly one owner tuple does not hold. (It does hold for ASG as member of PROJ.)
- Why it matters: a duplicated employee row is no longer a fragment, it is an uncontrolled copy. If E1's title changes, both copies must be updated or the database disagrees with itself (update anomaly).
- How the AI presented it: the AI noticed the possibility in one sentence ("their record can be replicated or partitioned") and wrote "duplicate elimination" into the reconstruction, but still presented the scheme as a fragmentation and never flagged that a correctness rule fails. The error was softened, not stated.

### PAY — full replication at all sites: not a fragmentation (allocation decision)
- All three copies verified identical to the original (0 differences each way).
- The choice is reasonable for a 5-row lookup table used by Query 3 at every site, but it is replication, not fragmentation, and the AI did not mention its cost: a salary change must be propagated to all three copies consistently.

### The three common queries, run against the fragmented design
- Q1 (employees on Montreal projects, run locally at Site 1): James Smith, Mary Jones, Michael Miller, David Jackson, Barbara White. Correct.
- Q2 (Vancouver projects with budgets): Product Y (250000), AI Platform (400000). Correct.
- Q3 (salary for title Elec. Eng.): 90000, answered locally from the replicated PAY1. Note: finding an employee's title first is not possible locally at Site 1 under the AI's EMP design, because E5 is stored only in EMP2 and EMP3. Under the corrected design (EMP replicated) it is local; this is checked at the end of fragmentation-corrected.sql.

## Follow-up test: asking the AI to check its own EMP fragmentation (Prompt 2)

We put the E1 and E5 cases to the AI directly and asked whether its EMP fragmentation satisfies the three rules (prompt and output saved word for word in AI-USAGE-EVIDENCE.md). The AI then:
- judged completeness PASS, but with an honest and correct caveat: it only holds because every employee in our data has at least one assignment. **An employee with no assignment would appear in no ASG fragment and would be lost from every EMP fragment, a completeness failure hiding in the same design.** Our data has no such employee, which is the only reason the first test passed. (Inserting one employee with no assignment makes the "EMP missing" check in tests.sql report 1.)
- judged reconstruction PASS, correctly.
- judged disjointness FAIL, naming exactly E1 and E5, matching our SQL test row for row.
- explained the cause correctly (derived fragmentation over a many-to-many path through ASG) and offered two fixes: (A) primary horizontal fragmentation of EMP on a home-location attribute, or (B) accept overlap and manage EMP as replication. It also claimed that strict disjointness is "mathematically impossible" for multi-project employees; that holds only for fragmentation derived from ASG, since its own Fix A achieves disjointness.

## Our correction (fragmentation-corrected.sql)

We adopted the direction of the AI's Fix B, taken to its clean end: EMP is not fragmented at all. The full EMP relation (12 rows) is replicated at all three sites, like PAY, so every site can join its local ASG fragment against EMP locally, no row is copied by a rule-breaking derivation, and the fragmentation rules are simply not claimed for EMP. All copies verified identical (0 differences). Cost: a change to an employee row must be applied to three copies, acceptable for 12 rows. Fix A remains a valid alternative, and the better one for a large EMP relation, but requires adding a Location attribute to EMP, a schema change the original design does not have.

## Final design after correction

| Site | Contents |
|---|---|
| Site 1, Montreal | PROJ1, ASG1, EMP (full copy), PAY (full copy) |
| Site 2, Vancouver | PROJ2, ASG2, EMP (full copy), PAY (full copy) |
| Site 3, New York | PROJ3, ASG3, EMP (full copy), PAY (full copy) |

**Overall verdict on the AI strategy:** appropriate in its main lines (PROJ and ASG fragmentations are textbook-correct and match the query patterns), with one real correctness failure on EMP that the AI glossed over until challenged, and one silent trade-off (PAY replication cost). The strategy was usable only after independent testing, which is exactly what the brief warns about.
