namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50107 "Customer Process Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Customer Process Mgt.", 'OnBeforeProcessCustomer', '', false, false)]
    local procedure ValidateCustomerName(var Customer: Record Customer)
    begin
        // This validation only runs when ProcessCustomer is called.
        Customer.TestField(Name);
    end;
}
