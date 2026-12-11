namespace DefaultPublisher.DemoBC;

using Microsoft.Sales.Customer;

table 50103 "Trigger Demo Line"
{
    TableType = Temporary;

    fields
    {
        field(1; "Line No."; Integer)
        {
        }
        field(2; Quantity; Integer)
        {
            trigger OnValidate()
            var
                NegativeQuantityErr: Label 'Quantity must be zero or greater.';
            begin
                Trace.Add('Table Field.OnValidate: Quantity');
                if Quantity < 0 then
                    Error(NegativeQuantityErr);

                // This calculated field makes the table trigger's work visible on the card.
                "Line Amount" := Quantity * 10.0;
            end;

            trigger OnLookup()
            begin
                Trace.Add('Table Field.OnLookup: Quantity');
                Message('The table field handled the quantity lookup.');
            end;
        }
        field(3; "Line Amount"; Decimal)
        {
        }
        field(4; "Customer No."; Code[20])
        {
            TableRelation = Customer."No.";
        }
    }

    keys
    {
        key(PK; "Line No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        Trace.Add(StrSubstNo('Table.OnInsert: line %1', "Line No."));
    end;

    trigger OnModify()
    begin
        Trace.Add(StrSubstNo('Table.OnModify: line %1', "Line No."));
    end;

    trigger OnDelete()
    begin
        Trace.Add(StrSubstNo('Table.OnDelete: line %1', "Line No."));
    end;

    trigger OnRename()
    begin
        Trace.Add(StrSubstNo('Table.OnRename: line %1', "Line No."));
    end;

    var
        Trace: Codeunit "Trigger Demo Trace";
}

page 50103 "Page vs. Table Triggers"
{
    PageType = Card;
    SourceTable = "Trigger Demo Line";
    ApplicationArea = All;
    UsageCategory = Tasks;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Line No."; Rec."Line No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the primary key of this temporary demo line.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Change the quantity and leave the field to run both validation triggers.';
                    Lookup = true;
                    AssistEdit = true;

                    trigger OnValidate()
                    var
                        PageValidationMsg: Label 'Page field OnValidate ran. The table field trigger already calculated a line amount of %1.';
                    begin
                        Trace.Add('Page Field.OnValidate: Quantity');
                        Message(PageValidationMsg, Rec."Line Amount");
                    end;

                    trigger OnAssistEdit()
                    begin
                        Trace.Add('Page Field.OnAssistEdit: Quantity');
                        Message('The page field handled the assist-edit button.');
                    end;
                }
                field("Line Amount"; Rec."Line Amount")
                {
                    Editable = false;
                    DrillDown = true;
                    ToolTip = 'Shows the quantity multiplied by the demo unit price of 10.';

                    trigger OnDrillDown()
                    begin
                        Trace.Add('Page Field.OnDrillDown: Line Amount');
                        Message('%1 × 10 = %2', Rec.Quantity, Rec."Line Amount");
                    end;
                }
                field(CustomLookup; LookupValue)
                {
                    Caption = 'Custom Lookup';
                    Lookup = true;
                    ToolTip = 'Open this field lookup to choose a demo value.';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Trace.Add('Page Field.OnLookup: Custom Lookup');
                        case StrMenu('Standard,Priority') of
                            1:
                                Text := 'Standard';
                            2:
                                Text := 'Priority';
                            else
                                exit(false);
                        end;
                        exit(true);
                    end;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'Choose an existing customer from the standard lookup to run OnAfterLookup.';

                    trigger OnAfterLookup(Selected: RecordRef)
                    var
                        Customer: Record Customer;
                    begin
                        Selected.SetTable(Customer);
                        Trace.Add(StrSubstNo('Page Field.OnAfterLookup: customer %1', Customer."No."));
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateFromAL)
            {
                Caption = 'Validate Quantity from AL';
                ToolTip = 'Set the quantity to 3 using Record.Validate, which runs the table field trigger.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Validate Quantity from AL');
                    Rec.Validate(Quantity, 3);
                    Rec.Modify(true);
                    CurrPage.Update(false);
                end;
            }
            action(RenameDemoLine)
            {
                Caption = 'Rename Demo Line';
                ToolTip = 'Change the temporary line number to run the table OnRename trigger.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Rename Demo Line');
                    if not Rec.Get(Rec."Line No.") then
                        exit;
                    Rec.Rename(NextLineNo);
                    NextLineNo += 1;
                    CurrPage.Update(false);
                end;
            }
            action(RunModalDemo)
            {
                Caption = 'Open Modal Demo';
                ToolTip = 'Open another instance of the demo so you can exercise the page close triggers.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Open Modal Demo');
                    Page.RunModal(Page::"Page vs. Table Triggers");
                    Trace.Show();
                end;
            }
            action(RunSuccessfulTask)
            {
                Caption = 'Run Successful Background Task';
                ToolTip = 'Run a task that reaches OnPageBackgroundTaskCompleted.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Run Successful Background Task');
                    StartBackgroundTask(false);
                end;
            }
            action(RunFailingTask)
            {
                Caption = 'Run Failing Background Task';
                ToolTip = 'Run a task that reaches OnPageBackgroundTaskError.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Run Failing Background Task');
                    StartBackgroundTask(true);
                end;
            }
            action(ShowTriggerTrace)
            {
                Caption = 'Show Trigger Trace';
                ToolTip = 'Show the most recent page and table triggers in execution order.';

                trigger OnAction()
                begin
                    Trace.Add('Page Action.OnAction: Show Trigger Trace');
                    Trace.Show();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Trace.Add('Page.OnOpenPage');
        // Seed two records so Next and Previous can exercise OnNextRecord immediately.
        Rec."Line No." := 1;
        Rec.Insert(false);
        Rec."Line No." := 2;
        Rec.Insert(false);
        Rec.Get(1);
        NextLineNo := 3;
    end;

    trigger OnInit()
    begin
        Trace.Add('Page.OnInit');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Trace.Add('Page.OnFindRecord');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Trace.Add('Page.OnNextRecord');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add(StrSubstNo('Page.OnAfterGetRecord: line %1', Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trace.Add(StrSubstNo('Page.OnAfterGetCurrRecord: line %1', Rec."Line No."));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Trace.Add('Page.OnNewRecord');
        Rec."Line No." := NextLineNo;
        NextLineNo += 1;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Trace.Add('Page.OnInsertRecord');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Trace.Add('Page.OnModifyRecord');
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Trace.Add('Page.OnDeleteRecord');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Trace.Add('Page.OnQueryClosePage');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Trace.Add('Page.OnClosePage');
    end;

    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    begin
        Trace.Add(StrSubstNo('Page.OnPageBackgroundTaskCompleted (%1): %2', TaskId, Results.Get('Result')));
    end;

    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    begin
        Trace.Add(StrSubstNo('Page.OnPageBackgroundTaskError (%1): %2', TaskId, ErrorText));
        IsHandled := true;
    end;

    var
        Trace: Codeunit "Trigger Demo Trace";
        LookupValue: Text;
        NextLineNo: Integer;

    local procedure StartBackgroundTask(Fail: Boolean)
    var
        TaskId: Integer;
        Parameters: Dictionary of [Text, Text];
    begin
        if Fail then
            Parameters.Add('Fail', 'Yes');
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"Trigger Demo Background Task", Parameters);
    end;
}

codeunit 50103 "Trigger Demo Trace"
{
    SingleInstance = true;

    var
        Entries: List of [Text];

    procedure Add(Entry: Text)
    begin
        Entries.Add(Entry);
        if Entries.Count() > 40 then
            Entries.RemoveAt(1);
    end;

    procedure Show()
    var
        Entry: Text;
        Output: TextBuilder;
    begin
        foreach Entry in Entries do
            Output.AppendLine(Entry);
        Message('%1', Output.ToText());
    end;
}

codeunit 50104 "Trigger Demo Background Task"
{
    trigger OnRun()
    var
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
        DemoFailureErr: Label 'The demo task failed intentionally.';
    begin
        Parameters := Page.GetBackgroundParameters();
        if Parameters.ContainsKey('Fail') then
            Error(DemoFailureErr);

        Results.Add('Result', 'Demo task succeeded.');
        Page.SetBackgroundTaskResult(Results);
    end;
}
