namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50105 "Customer Event Management"
{
    // Demonstrates a standard table trigger event subscriber.
    // The check runs for regular Customer inserts, including inserts where
    // Insert(false) skips the table's OnInsert trigger.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeCustomerInsert(var Rec: Record Customer; RunTrigger: Boolean)
    begin
        // Only apply this demo rule to non-temporary records.
        if Rec.IsTemporary() then
            exit;

        // Avoid enforcing a mandatory name here:
        // some standard processes insert a Customer before filling its Name.
        // Read the field to demonstrate access without changing standard behavior.
        if Rec.Name = '' then
            exit;
    end;
}
