# SQL Server Verification Checklist

This checklist is for running the database project on a Windows machine with SQL Server and SQL Server Management Studio (SSMS).

## Prerequisites

- SQL Server 2016 SP1 or later; SQL Server 2019+ is recommended.
- SSMS connected to the intended local or remote SQL Server instance.
- Permission to create the `CampusEquipmentDB` database and its objects.

## Deployment order

Open each file in SSMS and execute it in this order:

1. `db/00_create_database.sql` — creates `CampusEquipmentDB` if it does not exist.
2. `db/01_schema.sql` — creates the five tables, keys, constraints, and indexes.
3. `db/02_seed_data.sql` — inserts repeatable demonstration data.
4. `db/03_q1_q2_q3_queries.sql` — runs the three analytical queries.
5. `db/04_q4_view.sql` — creates and queries the transfer view.
6. `db/05_q5_q6_functions.sql` — creates and calls both functions.
7. `db/06_q7_q10_procedures.sql` — creates both stored procedures.
8. `db/07_q8_q9_triggers.sql` — creates both triggers.

The scripts use `GO`, which SSMS understands as a batch separator. No SQLCMD mode is required.

## Run the assertion-based smoke tests

**Important:** `db/08_manual_smoke_tests.sql` deliberately changes sample stock, deletes a zero-stock inventory row, and temporarily creates a trigger that forces a Q10 failure. Run it only on a disposable development database.

Execute the complete file once the deployment scripts have succeeded. It prints `PASS:` messages for the following behaviors:

- Q7 adds 12 units per carton, rejects a missing/out-of-range carton count, and rejects a missing inventory row.
- Q8 records valid changes and rejects a multi-row update if any resulting quantity is negative. The test verifies that no row in the rejected statement was partially changed.
- Q9 rejects a mixed delete set if any selected row has positive stock, then allows deletion of the zero-stock row.
- Q10 completes a valid transfer and checks source quantity, destination quantity, transfer record, and the two StockHistory rows created by Q8.
- Q10 rejects same-store transfers, zero quantity, insufficient stock, and a missing destination inventory row.
- Q10 rolls back all changes when a temporary test trigger deliberately fails the transfer insert. The temporary trigger is dropped by the test script after the call.

At the end, the script returns the current `Inventory`, `Transfers`, and `StockHistory` rows for inspection.

## If a test fails

1. Stop at the first SQL Server error.
2. Copy the complete error message, including the `Msg` number and line number.
3. Include the SQL file name and the statement being executed.
4. Do not run the smoke-test script against production data.

[Local SQL Server results](live-results.md) — 20 checks passed.
