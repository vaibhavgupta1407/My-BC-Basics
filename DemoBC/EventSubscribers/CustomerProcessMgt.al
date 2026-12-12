namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

codeunit 50106 "Customer Process Mgt."
{
    procedure ProcessCustomer(var Customer: Record Customer)
    begin
        // This is a demonstration of an application-defined publisher.
        // No database change happens in this procedure.
        Customer.TestField("No.");

        OnBeforeProcessCustomer(Customer);

        // The real business process would continue here.
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeProcessCustomer(var Customer: Record Customer)
    begin
    end;
}
