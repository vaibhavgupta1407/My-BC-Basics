# Temporary Table vs. Normal Table in Business Central

A normal record writes to the database when inserted. A temporary record stores its rows in memory. Both support familiar record methods such as Insert, FindSet and Count.

## Practical AL example

Add the following procedure to a codeunit in the DemoBC project and call it from a sandbox action. It copies up to five existing customers into a temporary buffer, changes a name in the buffer and verifies that the database record is unchanged.

```al
procedure CompareNormalAndTemporaryRecords()
var
    Customer: Record Customer;
    TempCustomer: Record Customer temporary;
    OriginalName: Text[100];
begin
    if Customer.FindSet() then
        repeat
            TempCustomer := Customer;
            TempCustomer.Insert(false);
        until (Customer.Next() = 0) or (TempCustomer.Count() >= 5);

    if not TempCustomer.FindFirst() then begin
        Message('No customers found.');
        exit;
    end;

    OriginalName := TempCustomer.Name;
    TempCustomer.Name := CopyStr('Temporary demo name', 1, MaxStrLen(TempCustomer.Name));
    TempCustomer.Modify(false);

    Customer.Get(TempCustomer."No.");
    Message('Temporary name: %1\\Database name: %2', TempCustomer.Name, Customer.Name);
    if Customer.Name <> OriginalName then
        Error('The database name changed during the demo.');
end;
```

The normal Customer record is read-only in this example. Calling `Customer.Modify()` instead would write to the database; the example deliberately avoids that operation. Temporary records are not a security boundary: triggers and called procedures can still modify physical tables.

## Three approaches

- `Record Customer temporary`: temporary record variable using an existing table definition.
- `TableType = Temporary`: table object with no physical SQL table.
- `SourceTableTemporary = true`: page uses a temporary source record; populate it before displaying rows.

## When to use

Report buffers, previews, intermediate calculations and data transformation. Avoid unnecessarily large buffers because they consume service-tier memory.

## Testing

Use a sandbox with at least one customer. Run the procedure, compare the two names and confirm that the Customer Card remains unchanged. With no customers, expect the informational message. The example has not been compiled or executed in Business Central.

[Microsoft Learn: Temporary tables](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-temporary-tables)
