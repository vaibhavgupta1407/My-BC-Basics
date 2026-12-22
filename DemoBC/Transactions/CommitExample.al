namespace DefaultPublisher.DemoBC;

// Standalone learning example. Run only in a disposable sandbox.
// Use an unused object ID within your extension's configured ID range.
table 50190 "Commit Demo Entry"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry ID"; Guid)
        {
            DataClassification = SystemMetadata;
        }
        field(2; Description; Text[100])
        {
            DataClassification = SystemMetadata;
        }
    }
    keys
    {
        key(PK; "Entry ID")
        {
            Clustered = true;
        }
    }
}

codeunit 50190 "Commit Example"
{
    // Call this procedure from a standalone action in a sandbox.
    // Expected: the inserted demo entry is rolled back.
    procedure WithoutCommit()
    begin
        InsertDemoEntry('Without Commit');
        Error('Intentional error: the demo entry should be rolled back.');
    end;

    // Expected: the first entry remains; the second is rolled back.
    // Commit ends the entire current write transaction, not just this insert.
    procedure WithCommit()
    begin
        InsertDemoEntry('Before Commit');
        Commit();
        InsertDemoEntry('After Commit');
        Error('Intentional error: only the uncommitted demo entry is rolled back.');
    end;

    local procedure InsertDemoEntry(Description: Text[100])
    var
        DemoEntry: Record "Commit Demo Entry";
    begin
        DemoEntry.Init();
        DemoEntry."Entry ID" := CreateGuid();
        DemoEntry.Description := Description;
        DemoEntry.Insert(true);
    end;
}

page 50190 "Commit Demo Entries"
{
    PageType = List;
    SourceTable = "Commit Demo Entry";
    ApplicationArea = All;
    UsageCategory = Lists;
    Editable = false;
    Caption = 'Commit Demo Entries';

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field("Entry ID"; Rec."Entry ID")
                {
                    ApplicationArea = All;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestWithoutCommit)
            {
                ApplicationArea = All;
                Caption = 'Test Without Commit';
                ToolTip = 'Insert a demo entry and raise an error without committing.';
                trigger OnAction()
                var
                    CommitExample: Codeunit "Commit Example";
                begin
                    CommitExample.WithoutCommit();
                end;
            }
            action(TestWithCommit)
            {
                ApplicationArea = All;
                Caption = 'Test With Commit';
                ToolTip = 'Commit the first demo entry and roll back the second.';
                trigger OnAction()
                var
                    CommitExample: Codeunit "Commit Example";
                begin
                    CommitExample.WithCommit();
                end;
            }
        }
    }
}

// Testing:
// 1. Publish to a sandbox and open Commit Demo Entries.
// 2. Run Test Without Commit, dismiss the error, and refresh the page.
//    No new entry should appear.
// 3. Run Test With Commit, dismiss the error, and refresh the page.
//    Only the Before Commit entry should appear.
// 4. Repeated runs create independent demo entries.
// Avoid explicit commits in posting and event subscribers unless the
// transaction boundary is intentional and partial completion is acceptable.
