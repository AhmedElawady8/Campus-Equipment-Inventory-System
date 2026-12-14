# SQL Server verification | Q1–Q10

**20 checks passed** on 14 December 2026 in SSMS 22, using local SQL Server Express 16.0 RTM. The database was created separately as `CampusQA_1214_B73D`. SSMS reported successful execution and printed `COMPLETE: Q1-Q10 passed.`

## Results

| Question | Observed behavior |
|---|---|
| Q1 | Five stores qualified. Main Campus Store led with 246 units worth 194,950.00. |
| Q2 | All 19 store and equipment pairs below their item average matched the expected quantities. |
| Q3 | Only equipment 8 (Microscope) had positive stock in store 1 and none in store 2. |
| Q4 | The view included 50 units and excluded 49. The source and destination names matched. The test transaction was rolled back. |
| Q5 | All five values matched Q1. A missing store returned zero. |
| Q6 | Four stores had one microscope each. The zero balance was excluded. |
| Q7 | Two cartons added 24 units and generated two history entries. |
| Q8 | A valid update was logged. A negative quantity blocked the entire multi-row update. |
| Q9 | A mixed deletion failed without removing either row. The zero-stock row alone could be removed. |
| Q10 | A transfer of 50 moved the balances from 125 and 50 to 75 and 100. A forced insert error rolled back both stock changes and their history. |

## Reproduce the run

Open `db/Verify.sql` in a fresh SSMS query tab with permission to create a database. Replace every occurrence of `CampusQA_1214_B73D` with a new unused database name such as `CampusQA_Run02`. Execute the entire file. The script refuses to reuse an existing database. It leaves the test database available for inspection.

The standalone script uses a fresh database in place of the default setup in 00, runs batches from 01–07, adds six result checks, then runs the 14 checks from 08. Regenerate or update the snapshot if the source scripts change. This run covered SQL behavior with sample data. It did not exercise the API, browser, or simultaneous clients.

## SSMS check messages

- PASS: Q1 matched all 5 expected rows.
- PASS: Q2 matched all 19 expected rows.
- PASS: Q3 matched all 1 expected rows.
- PASS: Q4 excludes 49 and includes 50 with correct names.
- PASS: Q5 all five totals and missing store.
- PASS: Q6 four stores with positive microscope stock.
- PASS: Q7 adds 12 units per carton and Q8 records each iteration.
- PASS: Q7 rejects a missing carton count.
- PASS: Q7 rejects a missing inventory row.
- PASS: Q7 rejects carton counts outside 1–5.
- PASS: Q8 records a valid quantity change.
- PASS: Q8 rejects the whole multi-row UPDATE when any resulting quantity is negative.
- PASS: Q9 rejects the entire delete set when any selected row has positive stock.
- PASS: Q9 allows deletion when the selected row has zero stock.
- PASS: Q10 completes the transfer and records both inventory changes.
- PASS: Q10 rejects identical source and destination stores.
- PASS: Q10 rejects a non-positive transfer quantity.
- PASS: Q10 rejects transfers larger than available source stock.
- PASS: Q10 rejects a transfer when either inventory row is missing.
- PASS: Q10 rolls back both stock updates, the transfer insert, and Q8 history rows after a downstream failure.
