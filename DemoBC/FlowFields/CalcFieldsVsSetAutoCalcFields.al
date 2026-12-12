namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

// Learning example: compare two ways to calculate the Customer Balance (LCY)
// FlowField without creating or changing any customer data.
pageextension 50108 "Customer FlowField Examples" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(CompareFlowFieldCalculation)
            {
                ApplicationArea = All;
                Caption = 'Compare CalcFields and SetAutoCalcFields';
                ToolTip = 'Calculate customer balances using two FlowField methods for the selected country or region.';

                trigger OnAction()
                var
                    CalcFieldsTotal: Decimal;
                    AutoCalcTotal: Decimal;
                    CalcFieldsCount: Integer;
                    AutoCalcCount: Integer;
                    CountryCode: Code[10];
                begin
                    // Work on new record variables; do not modify the page records.
                    CountryCode := Rec."Country/Region Code";

                    SumUsingCalcFields(CountryCode, CalcFieldsTotal, CalcFieldsCount);
                    SumUsingAutoCalcFields(CountryCode, AutoCalcTotal, AutoCalcCount);

                    Message(
                        'Country/Region Code: %1\CalcFields: %2 customers, total balance %3\SetAutoCalcFields: %4 customers, total balance %5',
                        CountryCode, CalcFieldsCount, CalcFieldsTotal,
                        AutoCalcCount, AutoCalcTotal);
                end;
            }
        }
    }

    local procedure SumUsingCalcFields(CountryCode: Code[10]; var TotalBalance: Decimal; var CustomerCount: Integer)
    var
        Customer: Record Customer;
    begin
        Customer.SetRange("Country/Region Code", CountryCode);

        if Customer.FindSet() then
            repeat
                // Explicitly calculate this FlowField for each customer.
                Customer.CalcFields("Balance (LCY)");
                TotalBalance += Customer."Balance (LCY)";
                CustomerCount += 1;
            until Customer.Next() = 0;
    end;

    local procedure SumUsingAutoCalcFields(CountryCode: Code[10]; var TotalBalance: Decimal; var CustomerCount: Integer)
    var
        Customer: Record Customer;
    begin
        Customer.SetRange("Country/Region Code", CountryCode);

        // Set the FlowField BEFORE reading records from the database.
        Customer.SetAutoCalcFields("Balance (LCY)");

        if Customer.FindSet() then
            repeat
                // No explicit CalcFields call is needed in this loop.
                TotalBalance += Customer."Balance (LCY)";
                CustomerCount += 1;
            until Customer.Next() = 0;
    end;
}
