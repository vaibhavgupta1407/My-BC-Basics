namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

// Demonstrates Init() and Clear() using a local record buffer.
// No customer records are inserted, modified, or deleted.
pageextension 50112 "Customer Init Clear Demo" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(CompareInitAndClear)
            {
                ApplicationArea = All;
                Caption = 'Compare Init and Clear';
                ToolTip = 'Compare how Init and Clear affect record fields, filters, and the current key.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                begin
                    PrepareDemoRecord(Customer);
                    ShowRecordState('Before Init', Customer);

                    // Init initializes non-primary-key fields (except timestamp fields).
                    // The customer number, filters, and current key remain unchanged.
                    Customer.Init();
                    ShowRecordState('After Init', Customer);

                    // Restore the same starting values before testing Clear.
                    PrepareDemoRecord(Customer);

                    // Clear initializes all record fields, removes filters,
                    // and restores the primary key as the current key.
                    Clear(Customer);
                    ShowRecordState('After Clear', Customer);
                end;
            }
        }
    }

    local procedure PrepareDemoRecord(var Customer: Record Customer)
    begin
        Customer.Reset();
        Customer."No." := 'DEMO-001';
        Customer.Name := 'Demo Customer';
        Customer.SetRange("No.", 'DEMO-001');

        // Use a non-primary key so the effect of Clear is visible.
        if not Customer.SetCurrentKey(Name) then
            Error('The Name sort order is not available.');
    end;

    local procedure ShowRecordState(Step: Text; var Customer: Record Customer)
    begin
        // GetView displays the current key, sort order, and filters.
        Message('%1\Customer No.: [%2]\Name: [%3]\Filters: [%4]\View: %5',
            Step, Customer."No.", Customer.Name, Customer.GetFilters(), Customer.GetView());
    end;
}
