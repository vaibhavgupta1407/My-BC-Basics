namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

// Run each action separately from Customer List > Processing > Field Validation Demo.
// All scenarios use an in-memory Customer record buffer. No database records are changed.
pageextension 50113 "Customer Field Validation Demo" extends "Customer List"
{
    actions
    {
        addlast(Processing)
        {
            group(FieldValidationDemo)
            {
                Caption = 'Field Validation Demo';

                action(DemoTestFieldRequired)
                {
                    ApplicationArea = All;
                    Caption = 'TestField - Required Value';
                    ToolTip = 'Demonstrates the standard error when a required field is blank.';

                    trigger OnAction()
                    var
                        DemoCustomer: Record Customer;
                    begin
                        PrepareDemoCustomer(DemoCustomer);
                        DemoCustomer.Name := '';

                        // Expected: standard error because Name is blank.
                        DemoCustomer.TestField(Name);
                    end;
                }

                action(DemoTestFieldExpectedValue)
                {
                    ApplicationArea = All;
                    Caption = 'TestField - Expected Value';
                    ToolTip = 'Demonstrates the standard error when a field does not match an expected value.';

                    trigger OnAction()
                    var
                        DemoCustomer: Record Customer;
                    begin
                        PrepareDemoCustomer(DemoCustomer);
                        DemoCustomer."Country/Region Code" := 'US';

                        // Expected: standard error because the actual value is US.
                        DemoCustomer.TestField("Country/Region Code", 'IN');
                    end;
                }

                action(DemoFieldErrorCustomRule)
                {
                    ApplicationArea = All;
                    Caption = 'FieldError - Custom Rule';
                    ToolTip = 'Demonstrates a field-specific error for a conditional business rule.';

                    trigger OnAction()
                    var
                        DemoCustomer: Record Customer;
                    begin
                        PrepareDemoCustomer(DemoCustomer);
                        DemoCustomer."Payment Terms Code" := '';

                        // Expected: custom field error for Payment Terms Code.
                        CheckCreditPolicy(DemoCustomer);
                    end;
                }

                action(DemoFieldValidationSuccess)
                {
                    ApplicationArea = All;
                    Caption = 'Successful Validation';
                    ToolTip = 'Runs both validation methods with values that satisfy the demo rules.';

                    trigger OnAction()
                    var
                        DemoCustomer: Record Customer;
                        ValidationPassedMsg: Label 'All field validation checks passed.';
                    begin
                        PrepareDemoCustomer(DemoCustomer);

                        DemoCustomer.TestField(Name);
                        DemoCustomer.TestField("Country/Region Code", 'IN');
                        CheckCreditPolicy(DemoCustomer);

                        Message(ValidationPassedMsg);
                    end;
                }
            }
        }
    }

    local procedure PrepareDemoCustomer(var DemoCustomer: Record Customer)
    begin
        Clear(DemoCustomer);
        // Direct assignment is intentional: this is a simulated record, not a saved customer.
        DemoCustomer."No." := 'DEMO-001';
        DemoCustomer.Name := 'Demo Customer';
        DemoCustomer."Country/Region Code" := 'IN';
        DemoCustomer."Credit Limit (LCY)" := 10000;
        DemoCustomer."Payment Terms Code" := '30D';
    end;

    local procedure CheckCreditPolicy(var DemoCustomer: Record Customer)
    var
        PaymentTermsRequiredErr: Label 'must be specified when the credit limit is greater than zero';
    begin
        // Illustrative custom policy, not a claim about standard BC validation.
        // FieldError does not check any condition by itself.
        if (DemoCustomer."Credit Limit (LCY)" > 0) and
           (DemoCustomer."Payment Terms Code" = '')
        then
            DemoCustomer.FieldError("Payment Terms Code", PaymentTermsRequiredErr);
    end;
}
