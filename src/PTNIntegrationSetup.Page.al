page 50100 "PTN Integration Setup"
{
    Caption = 'Integration Setup';
    PageType = Card;
    SourceTable = "PTN Integration Setup";
    UsageCategory = Administration;
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Specifies whether posted sales invoices are queued for the external system.';
                }
                field("Endpoint URL"; Rec."Endpoint URL")
                {
                    ToolTip = 'Specifies the HTTPS endpoint that receives the JSON messages.';
                }
                field(ApiKey; ApiKeyText)
                {
                    Caption = 'API Key';
                    ExtendedDatatype = Masked;
                    ToolTip = 'Specifies the API key for the endpoint. It is stored in isolated storage, never in a table field.';

                    trigger OnValidate()
                    begin
                        Rec.SetApiKey(ApiKeyText);
                    end;
                }
                field("Max. Attempts"; Rec."Max. Attempts")
                {
                    ToolTip = 'Specifies how many times a message is tried before it is marked as failed.';
                }
                field("Timeout (ms)"; Rec."Timeout (ms)")
                {
                    ToolTip = 'Specifies the HTTP timeout in milliseconds.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(OutboundMessages)
            {
                Caption = 'Outbound Messages';
                Image = Log;
                RunObject = page "PTN Outbound Messages";
                ToolTip = 'View queued, sent and failed messages.';
            }
        }
        area(Promoted)
        {
            actionref(OutboundMessages_Promoted; OutboundMessages)
            {
            }
        }
    }

    var
        [NonDebuggable]
        ApiKeyText: Text;

    trigger OnOpenPage()
    begin
        Rec.GetRecordOnce();
        if Rec.HasApiKey() then
            ApiKeyText := '********';
    end;
}
