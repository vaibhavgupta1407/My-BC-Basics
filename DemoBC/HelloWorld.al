// Welcome to your new AL extension.
// Remember that object names and IDs should be unique across all extensions.
// AL snippets start with t*, like tpageext - give them a try and happy coding!

namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

pageextension 50100 CustomerListExt extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(ShowCustomerFilterExamples)
            {
                ApplicationArea = All;
                Caption = 'Show Customer Filter Examples';
                ToolTip = 'Show how SetRange and SetFilter affect a customer query.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                begin
                    // SetRange matches one value or an inclusive range.
                    Customer.SetRange("Country/Region Code", 'US');
                    Customer.SetRange("No.", '10000', '20000');

                    // SetFilter supports operators and placeholders.
                    Customer.SetFilter("Balance (LCY)", '>%1', 0);

                    // An OR expression replaces the earlier country filter.
                    Customer.SetFilter("Country/Region Code", '%1|%2', 'US', 'CA');

                    // Calling SetRange without values clears the filter on this field.
                    Customer.SetRange("No.");

                    Message('%1 customers in US or CA have a positive balance.', Customer.Count());
                end;
            }
        }
    }

    trigger OnOpenPage();
    begin
        Message('App published: Hello world');
    end;
}
