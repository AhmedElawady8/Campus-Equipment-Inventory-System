# API Reference

Base URL during local development: `http://127.0.0.1:8000`  
Interactive OpenAPI docs: `/docs`

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Check database connectivity |
| GET | `/api/dashboard` | KPI summary |
| GET | `/api/stores` | List stores |
| GET | `/api/equipment` | List equipment |
| GET | `/api/inventory` | Inventory list; optional `store_id` and `equipment_id` filters |
| GET | `/api/transfers` | Latest 200 transfers |
| GET | `/api/history` | Latest 200 quantity changes |
| GET | `/api/analytics/store-values` | Calls Q5 scalar function for each store |
| POST | `/api/inventory/add-cartons` | Executes Q7 procedure |
| POST | `/api/transfers` | Executes Q10 transfer procedure |

## POST /api/inventory/add-cartons

```json
{"store_id":1,"equipment_id":1,"carton_count":2}
```

Carton count must be 1–5 and the inventory row must already exist. Each carton adds 12 units.

## POST /api/transfers

```json
{"equipment_id":1,"source_store_id":1,"destination_store_id":3,"quantity":20}
```

Rules: IDs and quantity must be positive; source and destination must differ; both inventory records must exist; source stock must be sufficient. SQL Server performs the atomic transaction.
