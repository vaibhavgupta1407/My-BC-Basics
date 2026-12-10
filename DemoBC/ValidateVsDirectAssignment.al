namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

table 50102 "Validation Example Line"
{
    TableType = Temporary;

    fields
    {
        field(1; "Line No."; Integer)
        {
        }
        field(2; Quantity; Decimal)
        {
            trigger OnValidate()
            begin
                "Line Amount" := Quantity * "Unit Price";
            end;
        }
        field(3; "Unit Price"; Decimal)
        {
        }
        field(4; "Line Amount"; Decimal)
        {
        }
    }

    keys
    {
        key(PK; "Line No.")
        {
            Clustered = true;
        }
    }
}

pageextension 50102 CustomerValidationExample extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            action(ShowValidationExample)
            {
                ApplicationArea = All;
                Caption = 'Show Validate vs. Assignment';
                ToolTip = 'Compare how direct assignment and Validate affect the line amount.';

                trigger OnAction()
                var
                    DirectLine: Record "Validation Example Line";
                    ValidatedLine: Record "Validation Example Line";
                    ComparisonMsg: Label 'Direct assignment: Quantity %1, Line Amount %2.\Validate: Quantity %3, Line Amount %4.';
                begin
                    DirectLine."Unit Price" := 10;
                    ValidatedLine."Unit Price" := 10;

                    // Direct assignment sets Quantity and skips its OnValidate trigger.
                    DirectLine.Quantity := 3;

                    // Validate sets Quantity and runs OnValidate, which recalculates Line Amount.
                    ValidatedLine.Validate(Quantity, 3);

                    Message(ComparisonMsg, DirectLine.Quantity, DirectLine."Line Amount",
                        ValidatedLine.Quantity, ValidatedLine."Line Amount");
                end;
            }
        }
    }
}
