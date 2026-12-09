namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

pageextension 50101 CustomerFindExamples extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(ShowCustomerFindExamples)
            {
                ApplicationArea = All;
                Caption = 'Show FindFirst and FindSet';
                ToolTip = 'Show the first customer and count all customers in the current customer’s country or region.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                    MatchingCustomers: Integer;
                begin
                    Customer.SetRange("Country/Region Code", Rec."Country/Region Code");

                    // FindFirst reads the first match in the current key order.
                    if not Customer.FindFirst() then begin
                        Message('No customers match the country or region filter.');
                        exit;
                    end;

                    Message('FindFirst found customer %1 (%2).', Customer."No.", Customer.Name);

                    // FindSet starts at the first match again. Next advances through the set.
                    if Customer.FindSet() then
                        repeat
                            MatchingCustomers += 1;
                        until Customer.Next() = 0;

                    Message('FindSet visited %1 matching customers.', MatchingCustomers);
                end;
            }
        }
    }
}
