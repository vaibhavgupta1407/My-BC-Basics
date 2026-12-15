namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

pageextension 50109 "Customer Temporary Table Demo" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(CompareCustomerTables)
            {
                ApplicationArea = All;
                Caption = 'Compare Temporary and Normal Tables';
                ToolTip = 'Rename an in-memory copy of the selected customer and compare it with the saved customer.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                    TempCustomer: Record Customer temporary;
                begin
                    // Read the saved row from the normal table.
                    if not Customer.Get(Rec."No.") then begin
                        Message('Select an existing customer first.');
                        exit;
                    end;

                    // Assignment copies the fields. Insert adds the row to the temporary table.
                    TempCustomer := Customer;
                    TempCustomer.Insert(false);

                    // Only the in-memory row changes.
                    TempCustomer.Name := 'Temporary demo name';
                    if TempCustomer.Name = Customer.Name then
                        TempCustomer.Name := 'Another temporary name';
                    TempCustomer.Modify(false);

                    // The same primary key now retrieves different names.
                    TempCustomer.Get(Customer."No.");
                    Customer.Get(TempCustomer."No.");
                    Message('Customer %1\Normal table: %2\Temporary table: %3',
                        Customer."No.", Customer.Name, TempCustomer.Name);
                end;
            }
        }
    }
}
