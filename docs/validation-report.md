# Validation Report

## Build checks and local SQL verification

| Check | Result | Notes |
|---|---|---|
| Python compilation | PASS | `python -m compileall -q backend tests` |
| Python unit tests | PASS | `python -m pytest -q` — 11 tests passed |
| Frontend JavaScript syntax | PASS | `node --check backend/app/static/app.js` |
| HTML parsing | PASS | Python standard-library `HTMLParser` accepted `backend/app/static/index.html` |
| SQL Server execution | PASS | [20 checks on local SQL Server Express](live-results.md) |

## What the Python tests cover

- A valid stock transfer request is accepted.
- Source and destination cannot be the same store.
- Transfer quantity must be positive.
- Carton count must be between 1 and 5, inclusive.

These tests validate the API request models. They do not prove that the stored procedures, triggers, views, functions, or SQL Server connection work against a live database.

## Repeat the Q7–Q10 tests

Run the ordered deployment scripts from the README in SQL Server Management Studio (SSMS). Then run `db/08_manual_smoke_tests.sql` against a disposable development database. The assertion-based smoke-test script checks:

- Q7 adds exactly 12 units per carton and rejects missing/invalid carton counts and missing inventory rows.
- Q8 records valid quantity changes and rejects a multi-row update if any row would become negative. It verifies that the other rows in that same statement are not partially updated.
- Q9 rejects a mixed delete set when at least one selected row has positive stock, then allows deletion of the zero-stock row.
- Q10 validates same-store, non-positive quantity, insufficient stock, and missing destination-row cases.
- Q10 rollback behavior by temporarily creating a test-only trigger that deliberately fails the transfer insert. The script verifies that both inventory quantities, transfer count, and stock-history count remain unchanged after rollback, then drops the temporary trigger.

