# Temporary Table vs. Normal Table in Business Central

A normal record writes to the database when inserted. A temporary record stores its rows in memory. Both support familiar record methods such as Insert, FindSet and Count.

## Practical AL example

[TemporaryVsNormalTable.al](TemporaryVsNormalTable.al) adds **Compare Temporary and Normal Tables** to the Customer List.

Both variables use the Customer table definition. The `temporary` keyword gives the second variable its own in-memory rows.

```al
Customer: Record Customer;
TempCustomer: Record Customer temporary;
```

1. `Customer.Get(Rec."No.")` reads the selected customer from the database.
2. `TempCustomer := Customer` copies the field values. `TempCustomer.Insert(false)` stores the copy in memory.
3. `TempCustomer.Modify(false)` saves a new name in memory. The `false` argument skips the table trigger. The `temporary` keyword determines where the row is stored.
4. Calling `Get` on each variable with the same customer number shows the two names. The temporary rows disappear when the action ends.

The normal Customer record is read-only in this example. Calling `Customer.Modify()` instead would write to the database; the example deliberately avoids that operation. Temporary records are not a security boundary: triggers and called procedures can still modify physical tables.

## Three approaches

- `Record Customer temporary`: temporary record variable using an existing table definition.
- `TableType = Temporary`: table object with no physical SQL table.
- `SourceTableTemporary = true`: page uses a temporary source record; populate it before displaying rows.

## When to use

Report buffers, previews, intermediate calculations and data transformation. Avoid unnecessarily large buffers because they consume service-tier memory.

## Testing

Publish DemoBC to a sandbox, open **Customers**, select a customer and run **Compare Temporary and Normal Tables** under **Processing**. Compare the names in the message, then reopen the Customer Card to confirm the saved name is unchanged.

[Microsoft Learn: Temporary tables](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-temporary-tables)
