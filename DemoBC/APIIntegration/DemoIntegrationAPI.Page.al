namespace DefaultPublisher.DemoBC;

page 50121 "Demo Integration API"
{
    PageType = API;
    Caption = 'Demo Integration API';

    APIPublisher = 'mybcbasics';
    APIGroup = 'integration';
    APIVersion = 'v1.0';

    EntityName = 'demoRequest';
    EntitySetName = 'demoRequests';

    SourceTable = "Demo Integration Request";
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                    Editable = false;
                }
                field(externalReference; Rec."External Reference")
                {
                    Caption = 'External Reference';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                }
            }
        }
    }
}
