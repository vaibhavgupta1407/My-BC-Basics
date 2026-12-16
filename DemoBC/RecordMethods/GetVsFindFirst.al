namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

// Demonstrates record retrieval without modifying customer data.
// Adjust the object ID if it conflicts with another extension object.
pageextension 50111 "Customer Record Methods Demo" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(CompareGetAndFindFirst)
            {
                ApplicationArea = All;
                Caption = 'Compare Get and FindFirst';
                ToolTip = 'Compare primary key retrieval with filter-based retrieval using the selected customer.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                    SelectedNo: Code[20];
                    CountryCode: Code[10];
                begin
                    SelectedNo := Rec."No.";

                    // Get retrieves a record by its primary key.
                    if not Customer.Get(SelectedNo) then begin
                        Message('Select an existing customer first.');
                        exit;
                    end;

                    CountryCode := Customer."Country/Region Code";
                    Message('Get: %1 - %2', Customer."No.", Customer.Name);

                    // Get ignores ordinary filters, but not security filters.
                    // Exclude the selected customer to demonstrate the difference.
                    Customer.SetFilter("No.", '<>%1', SelectedNo);
                    if Customer.Get(SelectedNo) then
                        Message('Get still retrieves customer %1 despite the filter.', Customer."No.");

                    // Reset removes the previous filters and restores the primary key.
                    Customer.Reset();
                    Customer.SetRange("Country/Region Code", CountryCode);
                    Customer.SetCurrentKey("No.");

                    // FindFirst respects filters and the current key.
                    if Customer.FindFirst() then
                        Message('FindFirst: %1 - %2 (Country/Region: %3)',
                            Customer."No.", Customer.Name, CountryCode)
                    else
                        Message('No customer matches the filters.');

                    // FindFirst also respects a filter excluding the selected customer.
                    Customer.SetFilter("No.", '<>%1', SelectedNo);
                    if Customer.FindFirst() then
                        Message('Another matching customer: %1 - %2', Customer."No.", Customer.Name)
                    else
                        Message('No other customer matches the filters.');
                end;
            }
        }
    }
}
