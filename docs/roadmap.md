# Three-Phase Delivery Plan

The repository combines the three requested phases so it can be uploaded to GitHub as one coherent project. The folders make each phase easy to identify.

## Phase 1 — Assignment database and GitHub foundation

**Goal:** Preserve the Q1–Q10 assignment and make the database project reproducible.

Included:
- Five-table SQL Server schema with primary keys and foreign keys.
- Repeatable sample data for demonstration.
- Q1–Q3 analytical queries.
- Q4 view, Q5 scalar function, Q6 table-valued function.
- Q7 and Q10 stored procedures.
- Q8 and Q9 triggers.
- ERD, English Q1–Q10 requirements and conditions guide, and README.

Main folders: `db/`, `docs/`.

## Phase 2 — Technical review, validation, and reliability

**Goal:** Make the database behavior safer and easier to verify.

Included:
- Explicit validation for carton counts, transfer quantities, distinct stores, and inventory-row existence.
- Multi-row-safe trigger logic using `inserted` and `deleted` as sets.
- Transaction rollback on failed procedures.
- `UPDLOCK` and `HOLDLOCK` around transfer stock reads.
- Deterministic ordering of the two inventory-row locks in Q10 to reduce opposite-direction transfer deadlocks.
- SQL smoke-test script and backend request validation tests.

Main files: `db/06_q7_q10_procedures.sql`, `db/07_q8_q9_triggers.sql`, `db/08_manual_smoke_tests.sql`, `tests/`.

## Phase 3 — Backend API and interactive web interface

**Goal:** Let a user inspect stock and perform allowed operations without writing SQL manually.

Included:
- FastAPI application with Swagger documentation.
- SQLAlchemy + pyodbc connection to SQL Server.
- Parameterized read queries and Pydantic request validation.
- Dashboard KPIs and store valuation bars.
- Inventory filtering.
- Add-cartons form connected to Q7.
- Transfer form connected to Q10.
- Transfer ledger and StockHistory screen.

Main folder: `backend/`.

## Before production use

The app is a portfolio-grade foundation, not a fully deployed enterprise system. Add authentication, authorization, HTTPS, managed secrets, backups, monitoring, and integration tests against a dedicated SQL Server test database before connecting it to live inventory.
