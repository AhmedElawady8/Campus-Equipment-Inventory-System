# Architecture

## High-level flow

```text
Browser Dashboard
      | HTTP / JSON
      v
FastAPI Routes
      | SQLAlchemy + bound parameters
      v
SQL Server
  |-- Stores
  |-- Equipment
  |-- Inventory
  |-- Transfers
  |-- StockHistory
  |-- View / Functions
  |-- Stored Procedures
  |-- Triggers
```

## Design decisions

- The browser never connects directly to SQL Server.
- FastAPI validates request shapes and basic rules with Pydantic.
- Database business rules remain in SQL Server procedures and triggers.
- SQL statements use bound parameters rather than string concatenation.
- Q7 and Q10 are invoked through stored procedures.
- The API calls these transaction-owning procedures through an AUTOCOMMIT connection. This avoids wrapping a procedure-managed transaction in a second application-managed transaction.
- SQL `DECIMAL` values are serialized as strings so currency values are not converted to binary floating-point numbers before reaching the browser.
- Q8 writes history for inventory quantity changes. Q10 does not duplicate the history insert.
- The Q10 procedure locks source and destination inventory keys in ascending StoreID order before checking and updating stock.

## Transaction behavior

A successful Q10 call starts a transaction, validates the request, locks both inventory records, checks source availability, decreases source stock, increases destination stock, inserts the transfer row, and commits. If an error occurs, the CATCH block rolls back the transaction and rethrows the error. Q8's StockHistory inserts participate in the same transaction, so they roll back with it. The write API does not call `Session.commit()` around these procedures; the stored procedures own their transaction boundaries.

## Scope limits

- The interface is a single-operator dashboard; authentication and role permissions are not implemented.
- No endpoint creates or deletes stores/equipment. The application focuses on inventory, cartons, transfers, and audit history.
- Sample data and smoke tests are for development only.
- SQL scripts must be deployed manually before the API is started.
