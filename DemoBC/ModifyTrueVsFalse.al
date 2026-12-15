namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

table 50110 "Modify Demo Line"
{
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Quantity; Integer) { }
        field(3; "OnModify Calls"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
    }

    trigger OnModify()
    begin
        "OnModify Calls" += 1;
    end;
}

pageextension 50110 "Customer Modify Demo" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(CompareModifyTriggers)
            {
                ApplicationArea = All;
                Caption = 'Compare Modify(true) and Modify(false)';
                ToolTip = 'Update two temporary rows and compare how often the table OnModify trigger runs.';

                trigger OnAction()
                var
                    Line: Record "Modify Demo Line";
                    Summary: Text;
                begin
                    // Both rows start with zero quantity and zero trigger calls.
                    Line."Entry No." := 1;
                    Line.Insert();
                    Line."Entry No." := 2;
                    Line.Insert();

                    Line.Get(1);
                    Line.Quantity := 10;
                    Line.Modify(true); // Run the table OnModify trigger.

                    Line.Get(2);
                    Line.Quantity := 10;
                    Line.Modify(false); // Skip OnModify. Modify() has the same default.

                    // Read back the stored values for each row.
                    Line.Get(1);
                    Summary := StrSubstNo('Modify(true): Quantity = %1, OnModify calls = %2',
                        Line.Quantity, Line."OnModify Calls");
                    Line.Get(2);
                    Message('%1\Modify(false): Quantity = %2, OnModify calls = %3',
                        Summary, Line.Quantity, Line."OnModify Calls");
                end;
            }
        }
    }
}
