# Q1–Q10 Requirements and Conditions Guide

This guide is written for project reviews and technical interviews. For each question, it explains what the requirement asks for, the conditions that must be satisfied, the SQL feature used, and the expected result.

## Database tables

| Table | Purpose | Important columns |
|---|---|---|
| `Stores` | Defines campus storage locations | `StoreID` PK, `StoreName`, `City` |
| `Equipment` | Defines equipment and unit cost | `EquipmentID` PK, `EquipmentName`, `UnitCost` |
| `Inventory` | Stores the quantity of each item at each store | `StoreID` FK, `EquipmentID` FK, `Quantity`; composite primary key |
| `Transfers` | Records movements between stores | `TransferID` identity PK, `EquipmentID`, `SourceStoreID`, `DestinationStoreID`, `Quantity` |
| `StockHistory` | Records old and new quantities after actual changes | `HistoryID` identity PK, `StoreID`, `EquipmentID`, `OldQuantity`, `NewQuantity` |

### Why does Inventory use a composite primary key?

An inventory row is identified by the combination of a store and an equipment item. The pair `(StoreID, EquipmentID)` must be unique. The same equipment can exist in multiple stores, and one store can hold many equipment items.

---

## Q1 — GROUP BY and HAVING

**Requirement:** Group inventory by store. Show the store name, total units, and total inventory value (`Quantity × UnitCost`). Keep only stores whose total inventory value is greater than 10,000.

**Conditions and checks:**
- Join `Stores` to `Inventory` using `StoreID`.
- Join `Inventory` to `Equipment` using `EquipmentID` to obtain `UnitCost`.
- Calculate total units with `SUM(Quantity)`.
- Calculate total value with `SUM(Quantity * UnitCost)`.
- Group the result by store using `GROUP BY`.
- Filter the aggregated store value using `HAVING ... > 10000`.

**Why HAVING instead of WHERE?** `WHERE` filters individual rows before grouping. `HAVING` filters groups after aggregate values such as `SUM` have been calculated.

**Expected result:** One row per qualifying store, including its total units and total inventory value.

## Q2 — Correlated Subquery

**Requirement:** Find inventory records whose quantity is below the average quantity for the same equipment item across stores.

**Conditions and checks:**
- The outer query reads each row from `Inventory` using alias `i`.
- The inner query calculates `AVG(Quantity)` for the same `EquipmentID`.
- Correlate the inner query to the current outer row with `i2.EquipmentID = i.EquipmentID`.
- Keep the outer row only when its quantity is less than that item's average quantity.

**Why is it correlated?** The inner query depends on the `EquipmentID` value from the current row of the outer query.

**Expected result:** Inventory rows below the average for their own equipment item. It is not one average across all equipment types.

## Q3 — Set Operator: EXCEPT

**Requirement:** Find equipment item IDs stocked in Store 1 but not in Store 2. Positive quantities only.

**Conditions and checks:**
- The first query returns `EquipmentID` values where `StoreID = 1` and `Quantity > 0`.
- The second query returns `EquipmentID` values where `StoreID = 2` and `Quantity > 0`.
- `EXCEPT` returns distinct rows from the first result that do not appear in the second result.
- Both queries must return the same number of columns with compatible data types.

**Expected result:** Equipment IDs with positive stock in Store 1 and no positive stock in Store 2.

## Q4 — VIEW and JOIN

**Requirement:** Create a view showing transfer ID, equipment item name, source store name, destination store name, and quantity. Include transfers of at least 50 units.

**Conditions and checks:**
- Use `Transfers` as the main table.
- Join `Equipment` to get the equipment name.
- Join `Stores` twice: once for the source and once for the destination.
- Give the two `Stores` references different aliases, such as `source_store` and `destination_store`.
- Filter with `Quantity >= 50`.

**Expected result:** A reusable virtual table for qualifying transfers. A view stores the query definition, not a separate copy of the result rows.

## Q5 — Scalar Function

**Requirement:** Create a scalar function that accepts a store ID and returns the store's total inventory value, or zero if there is no inventory value. Use it for all stores.

**Conditions and checks:**
- Input parameter: `@StoreID`.
- Join `Inventory` to `Equipment`.
- Calculate `SUM(Quantity * UnitCost)`.
- Return one numeric value, not a table.
- Use `ISNULL` to return zero when `SUM` returns `NULL`.
- Call the function from a `SELECT` over `Stores` to calculate the value for every store.

**Expected result:** One total inventory value for each store.

## Q6 — Table-Valued Function

**Requirement:** Create a table-valued function that accepts an equipment item ID and returns store names and quantities for that item, restricted to positive stock. Query the function in the `FROM` clause.

**Conditions and checks:**
- Input parameter: `@EquipmentID`.
- Join `Inventory` to `Stores`.
- Return a table containing `StoreName` and `Quantity`.
- Filter with `Quantity > 0`.
- Use the function as a row source in the `FROM` clause.

**Expected result:** A result set listing stores that have positive stock of the requested equipment item.

## Q7 — Stored Procedure and WHILE Loop

**Requirement:** Create a stored procedure that accepts a store ID, equipment item ID, and carton count from 1 to 5. Each carton contains 12 units. Use a `WHILE` loop to add one carton at a time to an existing inventory row. Reject a missing inventory row, a missing count, or a count outside 1–5.

**Conditions and checks:**
- Input parameters: `@StoreID`, `@EquipmentID`, and `@CartonCount`.
- Reject `NULL` carton count.
- Reject a count below 1 or above 5.
- Confirm that the `Inventory` row exists for the supplied store and equipment IDs.
- Initialize a counter at 1.
- Continue while `@Counter <= @CartonCount`.
- Each loop iteration updates the quantity by `+12`.
- Increment the counter by 1 after each iteration.

**Expected result:** The final quantity increases by `CartonCount × 12`. Because Q8 also applies, each loop iteration is a separate valid quantity update and creates its own history row.

## Q8 — AFTER UPDATE Trigger

**Requirement:** Use an `AFTER UPDATE` trigger to reject any inventory update that would make a quantity negative, including multi-row updates. Record old and new quantities for each actual valid quantity change.

**Conditions and checks:**
- The trigger must be `AFTER UPDATE` on `Inventory`.
- `inserted` contains the new versions of the affected rows.
- `deleted` contains the old versions of the affected rows.
- Check the complete `inserted` set, not just one row.
- If any row in `inserted` has `Quantity < 0`, raise an error with `THROW`. The whole triggering update statement must fail.
- Insert history rows into `StockHistory` for valid changes.
- Join `inserted` to `deleted` using the composite key `(StoreID, EquipmentID)`.
- Record only actual quantity changes with `inserted.Quantity <> deleted.Quantity`.

**Expected result:** A valid update creates one history row per changed inventory row. If any row in a multi-row update would become negative, the entire update is rejected.

**Scope note:** The assignment specifically asks the trigger to reject negative values caused by `UPDATE`. This trigger does not validate `INSERT` statements. A production database would normally also enforce a non-negative quantity rule at the table level, but adding a `CHECK` constraint would prevent this particular trigger exercise from demonstrating its negative-update validation.

## Q9 — INSTEAD OF DELETE Trigger

**Requirement:** Use an `INSTEAD OF DELETE` trigger to intercept inventory deletion. Reject all selected rows if any selected row has a positive quantity; otherwise delete the selected records.

**Conditions and checks:**
- The trigger must be `INSTEAD OF DELETE` on `Inventory`.
- `deleted` contains all rows targeted by the original `DELETE` statement.
- Use `EXISTS` to check whether any selected row has `Quantity > 0`.
- If at least one selected row has positive stock, raise an error and reject the entire delete operation.
- If no selected row has positive stock, explicitly delete the selected rows inside the trigger.
- Match the selected rows to the base table using `(StoreID, EquipmentID)`.

**Expected result:** A row with positive stock cannot be deleted. A set containing only zero-quantity rows can be deleted. The trigger must treat a multi-row delete as one all-or-nothing operation.

**Why does the DELETE inside the trigger not call the same trigger forever?** SQL Server processes a DML statement issued against the same table by its `INSTEAD OF` trigger as the underlying table operation; it does not recursively invoke that same `INSTEAD OF` trigger for that statement.

## Q10 — Stored Procedure, Transaction, and TRY/CATCH

**Requirement:** Create a procedure that accepts an equipment item ID, source store ID, destination store ID, and positive quantity. Require distinct stores and existing inventory rows. Deduct sufficient source stock, increase destination stock, and record the transfer. Use a transaction and `TRY/CATCH`.

**Conditions and checks:**
- Input parameters: `@EquipmentID`, `@SourceStoreID`, `@DestinationStoreID`, and `@Quantity`.
- The quantity must be greater than zero.
- Source and destination store IDs must be different.
- An inventory row for the equipment item must exist in both stores.
- The source quantity must be sufficient: `SourceQuantity >= @Quantity`.
- Subtract the requested quantity from the source row.
- Add the same quantity to the destination row.
- Insert one corresponding row into `Transfers`.
- Keep the validation, stock updates, and transfer insert inside one transaction.
- Commit when every operation succeeds.
- In `CATCH`, use `IF XACT_STATE() <> 0` before `ROLLBACK`, then rethrow the original error with `THROW`.
- `XACT_STATE()` returns `1` for an active committable transaction, `-1` for an active uncommittable transaction, and `0` when no user transaction is active. The `<> 0` condition covers both active states and avoids issuing `ROLLBACK` when there is no active transaction.
- `SET XACT_ABORT ON` makes many run-time errors terminate the transaction; `THROW` honors this setting.
- `UPDLOCK` and `HOLDLOCK` protect the inventory rows while the procedure reads the source balance and performs the transfer.

**Expected result:** Either the source deduction, destination addition, and transfer record all succeed together, or all changes are rolled back.

### Why are the inventory locks acquired in StoreID order?

Two users could request opposite transfers at the same time. Acquiring the two inventory locks in a consistent order reduces the chance that one transaction holds the source row while waiting for the destination row and another transaction holds those same rows in the opposite order. It reduces deadlock risk; it does not guarantee that deadlocks can never occur.

---

## Overall project flow

1. **Q1–Q3:** Query and compare inventory data.
2. **Q4–Q6:** Create reusable database objects: a view and functions.
3. **Q7:** Add stock under controlled conditions using a loop.
4. **Q8–Q9:** Protect inventory updates and deletions, and maintain stock history.
5. **Q10:** Transfer stock safely as one atomic transaction.
