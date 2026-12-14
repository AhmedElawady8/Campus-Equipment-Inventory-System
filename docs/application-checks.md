# Application checks | 14 December 2026

The FastAPI server started under Python 3.15. HTTP requests for the dashboard, JavaScript, stylesheet and OpenAPI schema returned 200. Invalid carton counts, same-store transfers, zero quantities and malformed inventory filters returned 422.

## Database boundary

ODBC Driver 18 returned SQLSTATE 08001 (shared memory error 5) from the isolated Windows process. The live health endpoint returned HTTP 503. The SQL-only SSMS checks are documented separately in live-results.md. The complete browser-to-SQL Server path remains unverified.

## Browser and API results with a temporary test database

The unchanged browser UI called FastAPI over localhost. A test-only SQLite adapter provided the seed records, adapted SQL Server syntax and simulated both procedures. The adapter is excluded from the application. The eight GET routes returned 200 with this adapter.

| Browser action | Observed result |
|---|---|
| Load overview | 5 stores, 8 items, 775 units, EGP 612,150 |
| Add two cartons of CAT6 cable at Main Campus | 24 units added |
| Filter by store and equipment | 124 units worth EGP 14,880 |
| Attempt to transfer 9,999 units | Insufficient stock, empty ledger |
| Transfer 20 to Science Store | Main Campus 124 to 104, Science 50 to 70 |
| Review history | Two +12 entries, one -20 and one +20 |
| Reload and refresh | 799 units, EGP 615,030 |
| Refresh against unavailable SQL Server | Database unavailable, no success message |

## Changes

- Show a refresh confirmation only after a successful reload. Clear stale overview totals on failure.
- Serialize UTC datetime2 timestamps with a Z suffix. The serializer was checked separately because SQLite supplied text timestamps.
- Limit ODBC login waits to five seconds on new server starts.
