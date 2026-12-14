# Campus Equipment Inventory System

Track equipment across campus stores, receive stock by the carton, and move units between locations. A **FastAPI** dashboard shows current balances and inventory value, while **SQL Server** handles transfers and records quantity changes.

[Quick start](#quick-start) · [Database design](#database-design) · [API](#api) · [Testing](#testing) · [SQL exercises](#sql-exercises)

## How a transfer works

The sample database contains **5 stores**, **8 equipment types**, and **775 units** worth **EGP 612,150**. On a fresh database, transferring 20 CAT6 network cables from Main Campus to Science produces the following balances.

| Location | Before | Change | After |
| --- | ---: | ---: | ---: |
| Main Campus Store | 100 | −20 | 80 |
| Science Store | 50 | +20 | 70 |
| **Combined stock** | **150** | **0** | **150** |

One successful transfer creates **one transfer record and two stock history entries**. If the transfer record cannot be saved, SQL Server rolls back both balance changes and their history entries.

The dashboard also lets you filter stock by store and equipment, compare inventory values, and review the latest 200 transfers and quantity changes. Receiving stock adds 12 units per carton, with a limit of five cartons per request.

## Quick start

These instructions use Windows PowerShell, Python 3.11 or later, SQL Server Express, SQL Server Management Studio (SSMS), and Microsoft ODBC Driver 18 for SQL Server. Run the PowerShell commands from the repository root.

### 1. Set up SQL Server

Connect to a development instance in SSMS with permission to create a database. The scripts use `CampusEquipmentDB`. Choose an instance where this name is unused for a clean setup.

| Order | Scripts | Purpose |
| --- | --- | --- |
| 1 | [00](db/00_create_database.sql) → [01](db/01_schema.sql) → [02](db/02_seed_data.sql) | Create the database, tables, indexes, and sample data |
| 2 | [04](db/04_q4_view.sql) → [05](db/05_q5_q6_functions.sql) | Create the reporting view and stock functions |
| 3 | [06](db/06_q7_q10_procedures.sql) → [07](db/07_q8_q9_triggers.sql) | Install the procedures and triggers before using the app |

[Script 03](db/03_q1_q2_q3_queries.sql) contains optional reporting queries. You can run it any time after step 1.

> [!WARNING]
> Skip `08_manual_smoke_tests.sql` during setup. It explicitly switches to `CampusEquipmentDB`, resets balances, and deletes sample records. Use the [isolated verification procedure](#testing) for SQL tests.

### 2. Install and configure the API

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Edit `.env` to match your instance. This example uses Windows Authentication and a local SQL Server Express instance.

```dotenv
SQLSERVER_SERVER=localhost\SQLEXPRESS
SQLSERVER_DATABASE=CampusEquipmentDB
SQLSERVER_DRIVER=ODBC Driver 18 for SQL Server
SQLSERVER_TRUSTED_CONNECTION=true
SQLSERVER_TRUST_SERVER_CERTIFICATE=true
```

For a default local instance, use `SQLSERVER_SERVER=localhost`. Keep credentials out of version control. The certificate trust setting above is intended for local development.

### 3. Start the application

```powershell
.\.venv\Scripts\python.exe -m uvicorn backend.app.main:app --reload
```

Open the [dashboard](http://127.0.0.1:8000/), [Swagger UI](http://127.0.0.1:8000/docs), or [database health check](http://127.0.0.1:8000/api/health). FastAPI serves the HTML, CSS, and JavaScript directly.

A successful health check returns `{"status":"ok","database":"connected"}`. If it returns HTTP 503, check the SQL Server instance name, the installed ODBC driver, and your Windows account’s access to the database.

## Database design

![Relationships between stores, equipment, inventory, transfers, and stock history](docs/erd.png)

- **Inventory** uses the composite key `(StoreID, EquipmentID)` to keep one balance per item at each store.
- **Transfers** records the source, destination, equipment, quantity, and UTC timestamp. The [transfer procedure](db/06_q7_q10_procedures.sql) locks both inventory rows in ascending store ID order to reduce deadlock risk.
- **StockHistory** captures old and new quantities for each changed row. The [triggers](db/07_q8_q9_triggers.sql) reject updates that produce negative balances and block a delete if any selected row still holds stock.

The [FastAPI routes](backend/app/routes.py) validate requests with [Pydantic models](backend/app/schemas.py). SQLAlchemy and pyodbc execute [read queries](backend/app/repository.py) and stored procedures. Each write procedure controls its own transaction.

## API

| Method | Endpoint | Purpose |
| --- | --- | --- |
| GET | `/api/health` | Check database connectivity |
| GET | `/api/dashboard` | Read totals and inventory value |
| GET | `/api/stores` | List locations |
| GET | `/api/equipment` | List items and unit costs |
| GET | `/api/inventory` | Filter by `store_id`, `equipment_id`, or both |
| GET | `/api/analytics/store-values` | Compare stock value across stores |
| GET | `/api/transfers` | Read the latest 200 transfers |
| GET | `/api/history` | Read the latest 200 quantity changes |
| POST | `/api/inventory/add-cartons` | Receive 1–5 cartons into an existing inventory row |
| POST | `/api/transfers` | Move units between two existing inventory rows |

To try the opening example, submit this body to `POST /api/transfers` in Swagger UI **once**. Each successful submission changes the database.

```json
{
  "equipment_id": 1,
  "source_store_id": 1,
  "destination_store_id": 3,
  "quantity": 20
}
```

Check [inventory for equipment 1](http://127.0.0.1:8000/api/inventory?equipment_id=1) and [stock history](http://127.0.0.1:8000/api/history) to see the result. See the [API reference](docs/api-reference.md) for more examples.

## Testing

| Scope | Recorded result | Coverage |
| --- | --- | --- |
| [Python tests](tests/) | **12 passed** | Request validation, decimal precision, and timestamp serialization |
| [SQL Server Express](docs/live-results.md) | **20 checks passed** | Q1–Q10, multi-row changes, and rollback after a forced failure |
| [Browser and API](docs/application-checks.md) | **Tested with SQLite** | Dashboard, filters, receipts, transfers, and history using simulated procedures |

The full browser → FastAPI → SQL Server workflow through ODBC still needs verification.

### Run the Python tests

```powershell
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe -m pytest -q
```

### Run SQL checks in isolation

1. Open [Verify.sql](db/Verify.sql) in a fresh SSMS query window.
2. Replace every occurrence of `CampusQA_1214_B73D` with the same unused test database name, such as `CampusQA_Run02`.
3. Execute the entire file. Look for 20 `PASS` messages and `COMPLETE: Q1-Q10 passed.` in the **Messages** tab.

The script creates a separate database and leaves it available for inspection. It contains a snapshot of the SQL scripts, so update it when the source scripts change.

## SQL exercises

The project grew out of ten database exercises. Each group links to its implementation.

| Exercises | Implementation |
| --- | --- |
| [Q1–Q3](db/03_q1_q2_q3_queries.sql) | Store valuation with `HAVING`, below-average stock with a correlated subquery, and stock comparison with `EXCEPT` |
| [Q4](db/04_q4_view.sql) | A view of transfers of at least 50 units with source and destination names |
| [Q5–Q6](db/05_q5_q6_functions.sql) | A scalar store valuation function and an inline table-valued stock lookup |
| [Q7 and Q10](db/06_q7_q10_procedures.sql) | Carton receipts and transactional stock transfers |
| [Q8–Q9](db/07_q8_q9_triggers.sql) | Multi-row update auditing and deletion rules |

[Requirements guide](docs/requirements-map.md) · [Visual exercise map](docs/q1-q10-revision-map.png) · [Architecture](docs/architecture.md)

## Deployment considerations

This portfolio project is intended for local development. The API has no user authentication or role checks. Before exposing it to other users, add access controls, prevent duplicate write requests, and test concurrent transfers against SQL Server. Direct inventory inserts also need a nonnegative quantity rule because the current validation trigger runs only on updates.

## License

Released under the [MIT License](LICENSE).
